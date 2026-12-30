local _, Addon = ...
local Market = Addon.Market
local AH = C_AuctionHouse
local Scan = { open = false }
Addon.Scan = Scan

local eventFrame = CreateFrame("Frame")
local events = {
    "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED",
    "COMMODITY_SEARCH_RESULTS_UPDATED", "COMMODITY_SEARCH_RESULTS_ADDED",
    "ITEM_SEARCH_RESULTS_UPDATED", "ITEM_SEARCH_RESULTS_ADDED",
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

function Scan.QueueAdd(name, targets)
    if not next(targets) then return nil, "There are no items to queue." end
    local queue = Scan.Queue()
    if not queue then return nil, "Could not identify your market." end
    local stored, count = {}, 0
    for id, quantity in pairs(targets) do
        stored[id] = quantity
        count = count + 1
    end
    queue[#queue + 1] = { name = name, targets = stored, count = count }
    return true
end

function Scan.RunQueue()
    local queue = Scan.Queue() or {}
    local targets, order = {}, {}
    for _, group in ipairs(queue) do
        local newItems = {}
        for id, quantity in pairs(group.targets) do
            if not targets[id] then newItems[#newItems + 1] = id end
            targets[id] = math.max(targets[id] or 0, quantity)
        end
        table.sort(newItems)
        for _, id in ipairs(newItems) do order[#order + 1] = id end
    end
    return Scan.Start(targets, order)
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

function Scan.Start(targets, items)
    if Scan.job then return nil, "A scan is already running." end
    if not AH or not AH.SendSearchQuery then return nil, "The WoW Forever Auction House API is unavailable." end
    if not Scan.open then return nil, "Open the Auction House to scan." end
    local book = Market.GetBook()
    if not book then return nil, "Could not identify your market." end
    if not items then
        items = {}
        for id in pairs(targets) do items[#items + 1] = id end
        table.sort(items)
    end
    if #items == 0 then return nil, "There are no items to scan." end
    local job = { book = book, targets = targets, items = items, index = 1, failed = 0, lastAction = GetTime() }
    Scan.job = job
    report(("Starting scan of %d items."):format(#items))

    local function step()
        if Scan.job ~= job then return end
        local now = GetTime()
        local current = job.current
        if current and now - job.lastAction >= 8 then
            advance(job, current.partial)
        elseif not current and not job.items[job.index] then
            Scan.job = nil
            report(("Scan finished: %d / %d items answered."):format(#items - job.failed, #items))
            return
        elseif now - job.lastAction >= 15 then
            Scan.Cancel("The Auction House stayed busy. Try scanning again.")
            return
        elseif now >= (Scan.nextRequest or 0) and AH.IsThrottledMessageSystemReady() then
            if not current then
                local id = job.items[job.index]
                current = { id = id, key = AH.MakeItemKey(id), pages = 1 }
                job.current = current
                job.lastAction = now
                Addon.ItemName(id)
            end
            if not current.sent and AH.GetItemKeyInfo(current.key) then
                current.sent = true
                job.lastAction = now
                Scan.nextRequest = now + 0.8
                AH.SendSearchQuery(current.key, {
                    { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false },
                }, true, 0, 0)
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
    if not current or not current.sent or current.more then return end
    if event == "COMMODITY_SEARCH_RESULTS_UPDATED" or event == "COMMODITY_SEARCH_RESULTS_ADDED" then
        if key == current.id then readResults(job, true) end
    elseif type(key) == "table" and key.itemID == current.id
        and key.itemLevel == current.key.itemLevel and key.itemSuffix == current.key.itemSuffix
        and key.battlePetSpeciesID == current.key.battlePetSpeciesID then
        readResults(job, false)
    end
end)
