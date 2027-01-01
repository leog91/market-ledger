local _, Addon = ...
local Market = Addon.Market
local AH = C_AuctionHouse
local Scan = { open = false }
Addon.Scan = Scan
local QUICK_BATCH_SIZE = 50
local priceSort

local eventFrame = CreateFrame("Frame")
local events = {
    "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED",
    "COMMODITY_SEARCH_RESULTS_UPDATED", "COMMODITY_SEARCH_RESULTS_ADDED",
    "ITEM_SEARCH_RESULTS_UPDATED", "ITEM_SEARCH_RESULTS_ADDED",
    "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED", "AUCTION_HOUSE_BROWSE_RESULTS_ADDED", "AUCTION_HOUSE_BROWSE_FAILURE",
}
for _, event in ipairs(events) do eventFrame:RegisterEvent(event) end

local function report(message)
    Scan.message = message
    if Addon.ScanUpdated then Addon.ScanUpdated() end
end

function Scan.Queue()
    local key = Market.GetMarketKey()
    if not key then return end
    local queue = MarketLedgerDB.scanQueues[key]
    if not queue then
        queue = {}
        MarketLedgerDB.scanQueues[key] = queue
    end
    return queue
end

local function auctionableTargets(targets)
    local eligible, count = {}, 0
    for id, quantity in pairs(targets) do
        if not Addon.BoundFishingCatches[id] then
            eligible[id] = quantity
            count = count + 1
        end
    end
    return eligible, count
end

function Scan.SupportsQuick()
    return not not (AH and AH.SearchForItemKeys and AH.GetBrowseResults and AH.HasFullBrowseResults and AH.RequestMoreBrowseResults)
end

function Scan.QueueAdd(name, targets, quick)
    if quick and not Scan.SupportsQuick() then return nil, "Quick prices are unavailable on this client." end
    local stored, count = auctionableTargets(targets)
    if count == 0 then return nil, "There are no auctionable items to queue." end
    local queue = Scan.Queue()
    if not queue then return nil, "Could not identify your market." end
    queue[#queue + 1] = { name = name, targets = stored, count = count, quick = quick or nil }
    return true
end

function Scan.RunQueue()
    local queue = Scan.Queue() or {}
    local targets, order, quick = {}, {}, {}
    for _, group in ipairs(queue) do
        local newItems = {}
        for id, quantity in pairs(group.targets) do
            if not targets[id] then
                newItems[#newItems + 1] = id
                quick[id] = group.quick
            elseif not group.quick then
                quick[id] = nil
            end
            targets[id] = math.max(targets[id] or 0, quantity)
        end
        table.sort(newItems)
        for _, id in ipairs(newItems) do order[#order + 1] = id end
    end
    return Scan.Start(targets, order, quick)
end

function Scan.Cancel(message)
    if not Scan.job then return end
    Scan.job = nil
    report(message or "Scan stopped.")
end

local function advance(job, quote)
    local current = job.current
    if quote then
        Market.Store(job.book, current.id, quote)
    else
        job.failed = job.failed + 1
    end
    job.current = nil
    job.index = job.index + 1
    report(("Scanned %d / %d."):format(job.index - 1, #job.items))
end

local function newQuickBatch(job)
    local current = { keys = {}, wanted = {}, rows = {}, pages = 1 }
    for index = job.index, math.min(#job.items, job.index + QUICK_BATCH_SIZE - 1) do
        local id = job.items[index]
        if not job.quick[id] then break end
        current.keys[#current.keys + 1] = AH.MakeItemKey(id)
        current.wanted[id] = true
    end
    return current
end

local function finishQuickBatch(job)
    local current = job.current
    local quotes, now = {}, GetServerTime()
    for _, row in pairs(current.rows) do
        local id = row.itemKey.itemID
        local quote = quotes[id]
        if not quote then
            quote = { at = now, units = 0, quick = true, complete = current.complete == true }
            quotes[id] = quote
        end
        quote.units = quote.units + (row.totalQuantity or 0)
        if row.minPrice and row.minPrice > 0 then
            quote.price = math.min(quote.price or row.minPrice, row.minPrice)
        end
    end
    local priced = 0
    for id, quote in pairs(quotes) do
        if quote.price then
            Market.Store(job.book, id, quote)
            priced = priced + 1
        end
    end
    job.failed = job.failed + #current.keys - priced
    job.index = job.index + #current.keys
    job.current = nil
    report(("Checked %d / %d items."):format(job.index - 1, #job.items))
end

local function readQuickResults(job, rows)
    if type(rows) ~= "table" then return end
    local current = job.current
    for _, row in ipairs(rows) do
        if not current.wanted[row.itemKey.itemID] then return end
    end
    for _, row in ipairs(rows) do
        local key = row.itemKey
        local variant = ("%d:%d:%d:%d"):format(key.itemID, key.itemLevel or 0, key.itemSuffix or 0, key.battlePetSpeciesID or 0)
        current.rows[variant] = row
    end
    current.complete = AH.HasFullBrowseResults()
    if current.complete or current.pages >= 8 then
        finishQuickBatch(job)
    else
        current.more = true
    end
end

local function readResults(job, commodity)
    local current = job.current
    local id, key = current.id, current.key
    local count, complete, get
    if commodity then
        count = AH.GetNumCommoditySearchResults(id)
        complete = AH.HasFullCommoditySearchResults(id)
        get = function(index) return AH.GetCommoditySearchResultInfo(id, index) end
    else
        count = AH.GetNumItemSearchResults(key)
        complete = AH.HasFullItemSearchResults(key)
        get = function(index) return AH.GetItemSearchResultInfo(key, index) end
    end
    if not AH.HasSearchResults(key) or (not complete and count == 0) then
        if current.pages == 1 and not current.retried then
            current.retried = true
            current.sent = false
        end
        return
    end
    local tiers = {}
    local units = 0
    for index = 1, count do
        local row = get(index)
        if row then
            local price = commodity and row.unitPrice or row.buyoutAmount
            local available = row.quantity or 0
            if commodity then
                available = available - (row.numOwnerItems or 0)
                if row.containsAccountItem and not row.containsOwnerItem then available = 0 end
            elseif row.containsOwnerItem or row.containsAccountItem then
                available = 0
            end
            if price and price > 0 and available > 0 then
                tiers[price] = (tiers[price] or 0) + available
                units = units + available
            end
        end
    end
    local quote = Market.Snapshot(tiers, complete, commodity, GetServerTime())
    if complete or units >= job.targets[id] or current.pages >= 8 then
        advance(job, quote)
    else
        current.partial = quote
        current.more = commodity and "commodity" or "item"
    end
end

function Scan.Start(targets, items, quick)
    if Scan.job then return nil, "A scan is already running." end
    if not AH or not AH.SendSearchQuery then return nil, "The WoW Forever Auction House API is unavailable." end
    if not Scan.open then return nil, "Open the Auction House to scan." end
    local book = Market.GetBook()
    if not book then return nil, "Could not identify your market." end
    targets = auctionableTargets(targets)
    local order = {}
    if items then
        for _, id in ipairs(items) do
            if targets[id] then order[#order + 1] = id end
        end
    else
        for id in pairs(targets) do order[#order + 1] = id end
        table.sort(order)
    end
    items = order
    if #items == 0 then return nil, "There are no items to scan." end
    local quickItems = quick == true and targets or quick or {}
    if next(quickItems) and not Scan.SupportsQuick() then return nil, "Quick prices are unavailable on this client." end
    priceSort = priceSort or { { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false } }
    local job = {
        book = book, targets = targets, items = items, quick = quickItems,
        index = 1, failed = 0, lastAction = GetTime(),
    }
    Scan.job = job
    report(("Starting scan of %d items."):format(#items))

    local function step()
        if Scan.job ~= job then return end
        local now = GetTime()
        local current = job.current
        if current and current.keys and now - job.lastAction >= 8 then
            finishQuickBatch(job)
        elseif current and now - job.lastAction >= 8 then
            advance(job, current.partial)
        elseif not current and not job.items[job.index] then
            Scan.job = nil
            report(("Scan finished: %d / %d items answered."):format(#items - job.failed, #items))
            return
        elseif now - job.lastAction >= 15 then
            Scan.Cancel("The Auction House stayed busy. Try scanning again.")
            return
        elseif now >= (Scan.nextRequest or 0) and AH.IsThrottledMessageSystemReady() then
            if not current and job.quick[job.items[job.index]] then
                current = newQuickBatch(job)
                job.current = current
            elseif not current then
                local id = job.items[job.index]
                current = { id = id, key = AH.MakeItemKey(id), pages = 1 }
                job.current = current
                job.lastAction = now
                Addon.ItemName(id)
            end
            if current.keys and (not current.sent or current.more) then
                job.lastAction = now
                Scan.nextRequest = now + 0.8
                if current.sent then
                    current.more = nil
                    current.pages = current.pages + 1
                    AH.RequestMoreBrowseResults()
                else
                    current.sent = true
                    Scan.sendingQuick = true
                    local ok = pcall(AH.SearchForItemKeys, current.keys, priceSort)
                    Scan.sendingQuick = nil
                    if not ok then Scan.Cancel("Quick price request failed. Use Scan list or try again.") end
                end
            elseif not current.keys and not current.sent and AH.GetItemKeyInfo(current.key) then
                current.sent = true
                job.lastAction = now
                Scan.nextRequest = now + 0.8
                AH.SendSearchQuery(current.key, priceSort, true, 0, 0)
            elseif current.more then
                local kind = current.more
                current.more = nil
                current.pages = current.pages + 1
                job.lastAction = now
                Scan.nextRequest = now + 0.8
                local commodity = kind == "commodity"
                local full
                if commodity then
                    full = AH.RequestMoreCommoditySearchResults(current.id)
                else
                    full = AH.RequestMoreItemSearchResults(current.key)
                end
                if full and job.current == current then readResults(job, commodity) end
            end
        end
        C_Timer.After(0.15, step)
    end
    step()
    return true
end

if hooksecurefunc and AH then
    local function onOtherBrowse()
        local current = Scan.job and Scan.job.current
        if current and current.keys and current.sent and not Scan.sendingQuick then
            Scan.Cancel("Quick scan stopped because another Auction House browse started.")
        end
    end
    for _, name in ipairs({ "SendBrowseQuery", "SearchForFavorites", "SearchForItemKeys" }) do
        if AH[name] then hooksecurefunc(AH, name, onOtherBrowse) end
    end
end

eventFrame:SetScript("OnEvent", function(_, event, key)
    if event == "AUCTION_HOUSE_SHOW" then
        Scan.open = true
        report("Scan at your faction's Auction House.")
        if Addon.AuctionOpened then Addon.AuctionOpened() end
        return
    elseif event == "AUCTION_HOUSE_CLOSED" then
        Scan.open = false
        Scan.Cancel("Auction House closed. Scan stopped.")
        report("Auction House closed. Showing saved prices.")
        return
    end
    local job = Scan.job
    local current = job and job.current
    if not current or not current.sent then return end
    if current.keys then
        if event == "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" then
            readQuickResults(job, AH.GetBrowseResults())
        elseif event == "AUCTION_HOUSE_BROWSE_RESULTS_ADDED" then
            readQuickResults(job, key)
        elseif event == "AUCTION_HOUSE_BROWSE_FAILURE" then
            finishQuickBatch(job)
        end
        return
    end
    if current.more then return end
    if event == "COMMODITY_SEARCH_RESULTS_UPDATED" or event == "COMMODITY_SEARCH_RESULTS_ADDED" then
        if key == current.id then readResults(job, true) end
    elseif type(key) == "table" and key.itemID == current.id
        and key.itemLevel == current.key.itemLevel and key.itemSuffix == current.key.itemSuffix
        and key.battlePetSpeciesID == current.key.battlePetSpeciesID then
        readResults(job, false)
    end
end)
