local addonName, Addon = ...
local Market, Scan = Addon.Market, Addon.Scan
local view = {
    mode = "watch", category = "all", alchemyGroup = "all", cookingGroup = "all",
    recipeKey = 11448, recipeKnowledge = "all", days = 30,
    watchSort = { key = "requirement" }, recipeSort = { key = "requirement" },
}
local window, controls
local accent = "|cff77dfb5"
local muted = "|cff9aabb6"
local reset = "|r"
local DEFAULT_WATCH_UNITS = 10
local WATCH_UNITS_DIGITS = 9
local WINDOW_WIDTH, LEFT_WIDTH, RIGHT_X = 1048, 472, 501
local watchCategories = {
    { key = "all", name = "All items", width = 73 },
    { key = "plants", name = "Plants", width = 64 },
    { key = "fishing", name = "Fishing", width = 68 },
    { key = "alchemy", name = "Alchemy", width = 77 },
    { key = "cooking", name = "Cooking", width = 76 },
}

local function money(copper)
    if copper == nil then return "--" end
    local amount = math.floor(math.abs(copper) + 0.5)
    local sign = copper < 0 and amount > 0 and "-" or ""
    local gold = math.floor(amount / 10000)
    local silver = math.floor(amount / 100) % 100
    local cents = amount % 100
    if gold > 0 then return ("%s%dg %02ds %02dc"):format(sign, gold, silver, cents) end
    if silver > 0 then return ("%s%ds %02dc"):format(sign, silver, cents) end
    return ("%s%dc"):format(sign, cents)
end

local function label(parent, x, y, width, template)
    local text = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlightSmall")
    text:SetPoint("TOPLEFT", x, -y)
    text:SetWidth(width)
    text:SetJustifyH("LEFT")
    return text
end

local function itemIcon(parent, x, y, size)
    local icon = parent:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", x, -y)
    icon:SetSize(size, size)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    return icon
end

local function button(parent, title, x, y, width, handler)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width, 24)
    b:SetPoint("TOPLEFT", x, -y)
    b:SetText(title)
    b:SetScript("OnClick", handler)
    return b
end

local function box(parent, x, y, width, text, limit, numeric)
    local edit = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
    edit:SetSize(width, 23)
    edit:SetPoint("TOPLEFT", x, -y)
    edit:SetAutoFocus(false)
    edit:SetMaxLetters(limit)
    edit:SetNumeric(numeric)
    edit:SetText(text)
    edit:SetScript("OnEscapePressed", edit.ClearFocus)
    edit:SetScript("OnEnterPressed", edit.ClearFocus)
    return edit
end

local function panel(parent, x, y, width, height)
    local f = CreateFrame("Frame", nil, parent)
    f:SetPoint("TOPLEFT", x, -y)
    f:SetSize(width, height)
    local bg = f:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.055, 0.075, 0.09, 0.96)
    return f
end

local function refresh()
    if Addon.Refresh then Addon.Refresh() end
end

local function setStatus(message)
    Scan.message = message
    refresh()
end

local priceBands = {
    { untilAge = Market.FRESH_SECONDS, label = "0-15 min", fresh = { 0.47, 0.87, 0.71 }, aged = { 0.34, 0.74, 0.51 } },
    { untilAge = 3600, label = "15-60 min", fresh = { 1, 0.90, 0.48 }, aged = { 1, 0.77, 0.25 } },
    { untilAge = 10800, label = "1-3 hours", fresh = { 1, 0.66, 0.36 }, aged = { 0.97, 0.50, 0.22 } },
    { untilAge = 86400, label = "Over 3h", fresh = { 0.98, 0.43, 0.45 }, aged = { 0.85, 0.31, 0.38 } },
}
local unscannedColor = { 0.60, 0.67, 0.71 }

local function priceColor(timestamp, now)
    if not timestamp then return unscannedColor[1], unscannedColor[2], unscannedColor[3] end
    local age = math.max(0, now - timestamp)
    local start = 0
    for index, band in ipairs(priceBands) do
        if age <= band.untilAge or index == #priceBands then
            local fraction = math.min(1, (age - start) / (band.untilAge - start))
            local from, to = band.fresh, band.aged
            return from[1] + fraction * (to[1] - from[1]),
                from[2] + fraction * (to[2] - from[2]),
                from[3] + fraction * (to[3] - from[3])
        end
        start = band.untilAge
    end
end

local function pricedMoney(copper, timestamp, now)
    if copper == nil then return money(nil) end
    local red, green, blue = priceColor(timestamp, now)
    local color = ("|cff%02x%02x%02x"):format(math.floor(red * 255), math.floor(green * 255), math.floor(blue * 255))
    return color .. money(copper) .. reset
end

local function addPriceLegend(parent)
    local legend = CreateFrame("Frame", nil, parent)
    legend:SetPoint("BOTTOMLEFT", 21, 8)
    legend:SetSize(515, 13)
    label(legend, 0, 0, 92):SetText(muted .. "Price scan age" .. reset)

    local function key(x, text, red, green, blue)
        local swatch = legend:CreateTexture(nil, "ARTWORK")
        swatch:SetPoint("TOPLEFT", x, -2)
        swatch:SetSize(9, 9)
        swatch:SetColorTexture(red, green, blue, 1)
        label(legend, x + 14, 0, 69):SetText(text)
    end
    for index, band in ipairs(priceBands) do
        local color = band.fresh
        key(91 + (index - 1) * 85, band.label, color[1], color[2], color[3])
    end
    key(431, "No scan", priceColor())
end

local function scanTime(timestamp, now)
    local minutes = math.floor(math.max(0, now - timestamp) / 60)
    local elapsed = minutes .. "m ago"
    if minutes >= 1440 then
        elapsed = ("%dd %dh ago"):format(math.floor(minutes / 1440), math.floor(minutes / 60) % 24)
    elseif minutes >= 60 then
        elapsed = ("%dh %dm ago"):format(math.floor(minutes / 60), minutes % 60)
    elseif minutes == 0 then
        elapsed = "just now"
    end
    return date("%b %d %H:%M", timestamp) .. "  |  " .. elapsed
end

local function quoteFor(book, id, detailed)
    local item = book and book[id]
    if detailed then return item and item.quote end
    return Market.PriceQuote(item)
end

local function showQuote(quote, now)
    if not quote then return "No scan yet" end
    local stamp = scanTime(quote.at, now)
    if not quote.price then
        local text = quote.complete and "No buyouts found" or "No buyouts in scanned listings"
        return text .. "  |  " .. stamp
    end
    local units = (quote.complete and "" or "at least ") .. quote.units .. " units"
    local source = quote.quick and "  |  Quick prices" or ""
    return pricedMoney(quote.price, quote.at, now) .. " each  |  " .. units .. "  |  " .. stamp .. source
end

local function linkItem(id)
    if not id then return end
    local _, link = C_Item.GetItemInfo(id)
    if not link then
        C_Item.RequestLoadItemDataByID(id)
        setStatus("The item link is loading. Try again in a moment.")
        return
    end
    if not ChatFrameUtil.InsertLink(link) then ChatFrameUtil.OpenChat(link) end
end

local function isFavorite(id, spellID)
    if id then return MarketLedgerDB.favorites[id] == true end
    return spellID ~= nil and MarketLedgerDB.favoriteSpells[spellID] == true
end

local function wasFavorite(id, spellID)
    if id then return MarketLedgerDB.removedFavorites[id] == true end
    return spellID ~= nil and MarketLedgerDB.removedFavoriteSpells[spellID] == true
end

local function toggleFavorite(id, spellID)
    local key = id or spellID
    if not key then return end
    local favorites = id and MarketLedgerDB.favorites or MarketLedgerDB.favoriteSpells
    local removed = id and MarketLedgerDB.removedFavorites or MarketLedgerDB.removedFavoriteSpells
    if favorites[key] then
        favorites[key] = nil
        removed[key] = true
    else
        favorites[key] = true
        removed[key] = nil
    end
    refresh()
end

local function favoriteStar(row, x, y)
    local star = CreateFrame("Button", nil, row)
    star:SetPoint("TOPLEFT", x, -y)
    star:SetSize(18, 18)
    star.icon = itemIcon(star, 2, 2, 14)
    star.icon:SetTexCoord(0, 1, 0, 1)
    star.icon:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_1")
    local function showTooltip(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(isFavorite(row.itemID, row.spellID) and "Remove favorite" or
            (wasFavorite(row.itemID, row.spellID) and "Restore favorite" or "Add favorite"))
        GameTooltip:Show()
    end
    local function hideTooltip(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
    star:SetScript("OnEnter", showTooltip)
    star:SetScript("OnLeave", hideTooltip)
    star:SetScript("OnHide", hideTooltip)
    star:SetScript("OnClick", function(self)
        toggleFavorite(row.itemID, row.spellID)
        if GameTooltip:IsOwned(self) then showTooltip(self) end
    end)
    return star
end

local function updateFavoriteStar(row)
    local starred = isFavorite(row.itemID, row.spellID)
    row.star.icon:SetDesaturated(not starred)
    row.star.icon:SetAlpha(starred and 1 or 0.38)
    row.star:SetShown(row.itemID ~= nil or row.spellID ~= nil)
end

local function itemHover(buttonFrame)
    buttonFrame:SetScript("OnEnter", function(self)
        if not self.itemID and not self.spellID then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if self.itemID then
            GameTooltip:SetItemByID(self.itemID)
            local quote = quoteFor(Market.GetBook(), self.itemID)
            local now = GetServerTime()
            GameTooltip:AddLine("Market Ledger: " .. showQuote(quote, now), 0.83, 0.89, 0.92, true)
            if self.profitAt then
                GameTooltip:AddLine("Oldest price in profit estimate: " .. scanTime(self.profitAt, now),
                    0.83, 0.89, 0.92, true)
            end
            if self.lotPrice then
                GameTooltip:AddLine(("Average to buy %d: %s each  |  %s"):format(self.lotUnits,
                    pricedMoney(self.lotPrice, self.lotAt, now), scanTime(self.lotAt, now)), 0.83, 0.89, 0.92, true)
            end
            if self.priceBaseline then
                local baseline = self.priceBaseline
                GameTooltip:AddLine(("24h comparison: %s at %s"):format(money(baseline.price),
                    date("%b %d %H:%M", baseline.at)), 0.83, 0.89, 0.92, true)
            end
            if self.openItem then
                GameTooltip:AddLine("Click to view this item in Market Ledger.", 0.6, 0.85, 0.76, true)
            end
            GameTooltip:AddLine("Shift-click to link in chat. Right-click to toggle favorite.", 0.6, 0.85, 0.76, true)
        else
            GameTooltip:SetSpellByID(self.spellID)
        end
        GameTooltip:Show()
    end)
    local function hideTooltip(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
    buttonFrame:SetScript("OnLeave", hideTooltip)
    buttonFrame:SetScript("OnHide", hideTooltip)
end

local function pricedItemRow(rows, index, parent)
    if rows[index] then return rows[index] end
    local row = CreateFrame("Button", nil, parent)
    row:SetPoint("TOPLEFT", 0, -(index - 1) * 19)
    row:SetSize(474, 19)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
    row.selection = row:CreateTexture(nil, "BACKGROUND")
    row.selection:SetAllPoints()
    row.selection:SetColorTexture(0.11, 0.27, 0.25, 1)
    row.selection:Hide()
    row.icon = itemIcon(row, 0, 1, 15)
    row.name = label(row, 40, 3, 304)
    row.name:SetWordWrap(false)
    row.price = label(row, 348, 3, 126)
    row.price:SetJustifyH("RIGHT")
    row.star = favoriteStar(row, 17, 0)
    itemHover(row)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row:SetScript("OnClick", function(self, mouseButton)
        if mouseButton == "RightButton" then toggleFavorite(self.itemID)
        elseif IsModifiedClick("CHATLINK") then linkItem(self.itemID)
        elseif self.onSelect then self.onSelect(self.itemID) end
    end)
    rows[index] = row
    return row
end

local function explain(buttonFrame, title, description)
    if buttonFrame.SetMotionScriptsWhileDisabled then buttonFrame:SetMotionScriptsWhileDisabled(true) end
    buttonFrame:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText(title)
        GameTooltip:AddLine(description, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    buttonFrame:SetScript("OnLeave", function(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
end

local function recipeIcon(record)
    if record.output then return Addon.ItemIcon(record.output) end
    return (C_Spell and C_Spell.GetSpellTexture(record.spellID)) or "Interface\\Icons\\INV_Misc_QuestionMark"
end

local function watchIDs(category, group)
    local items = {}
    if category == "favorites" or category == "removed" then
        local favorites = category == "favorites" and MarketLedgerDB.favorites or MarketLedgerDB.removedFavorites
        for id in pairs(favorites) do items[id] = 1 end
        return items
    end
    if category == "fishing" then
        for id in pairs(Addon.Fish) do items[id] = 1 end
        for id in pairs(Addon.FishingExtras) do items[id] = 1 end
    elseif category == "plants" or category == "all" then
        for id in pairs(Addon.Herbs) do items[id] = 1 end
    end
    if category ~= "plants" and category ~= "fishing" then
        local sources = {
            Addon.Consumables, Addon.Fish, Addon.CookingIngredients, Addon.TransmuteItems,
            Addon.StarterRecipes, MarketLedgerDB.recipes, MarketLedgerDB.pins, MarketLedgerDB.favorites,
            MarketLedgerDB.removedFavorites,
        }
        for _, source in ipairs(sources) do
            for id in pairs(source) do
                if category == "all" then
                    items[id] = 1
                elseif not Addon.Herbs[id] then
                    local itemGroup
                    if category == "cooking" then itemGroup = Addon.CookingGroup(id)
                    else itemGroup = Addon.AlchemyGroup(id) end
                    if itemGroup and (group == "all" or itemGroup == group) then items[id] = 1 end
                end
            end
        end
        for key, record in pairs(Addon.Recipes()) do
            local id = record.output
            local alchemy = record.profession == 171 or (record.profession == 129 and MarketLedgerDB.syncedRecipes[key])
            local cooking = record.profession == 185
            if id and (category == "all" and (alchemy or cooking or MarketLedgerDB.syncedRecipes[key])
                or category == "alchemy" and alchemy
                    and (group == "all" or Addon.AlchemyGroup(id, record) == group)
                or category == "cooking" and cooking and (group == "all" or group == "meals")) then
                items[id] = 1
            end
        end
    end
    if category == "all" then
        for id in pairs(Addon.FishingExtras) do items[id] = 1 end
    end
    return items
end

local function watchScanTargets(items)
    local targets = {}
    for id in pairs(items) do
        if not Addon.BoundFishingCatches[id] then targets[id] = MarketLedgerDB.watchUnits end
    end
    return targets
end

local function recipeState(record)
    if not record then return "" end
    local learned = Addon.RecipeKnowledge(record)
    if learned == true then return accent .. "Recipe learned" .. reset end
    if learned == false then return "|cffffbd8aRecipe not learned" .. reset end
    return muted .. "Recipe unchecked" .. reset
end

local function start(targets, quick)
    local ok, message = Scan.Start(targets, nil, quick)
    if not ok then setStatus(message) end
end

local function validWatchUnits(value)
    local units = tonumber(value)
    if units and units >= 1 and units < 10 ^ WATCH_UNITS_DIGITS and units % 1 == 0 then return units end
end

local function applyWatchUnits(input, activate)
    local units = validWatchUnits(input:GetText())
    if not units then
        input:SetText(tostring(MarketLedgerDB.watchUnits))
        if activate then setStatus("Enter a positive whole number of units.") end
        return
    end
    local changed = MarketLedgerDB.watchUnits ~= units or (activate and not view.volumeFilter)
    MarketLedgerDB.watchUnits = units
    input:SetText(tostring(units))
    if activate then view.volumeFilter = true end
    if changed then
        view.offset = 0
        refresh()
    end
end

local function readBatch()
    return math.max(1, tonumber(controls.crafts:GetText()) or 1)
end

local function drawChart(item, now, itemID)
    local c = controls
    for _, mark in ipairs(c.marks) do mark:Hide() end
    for _, line in pairs(c.lines) do line:Hide() end
    local data, today = Market.GetHistory(item, view.days, now)
    local firstDay = today - view.days + 1
    c.chartStart:SetText(date("!%b %d", firstDay * 86400))
    c.chartMiddle:SetText(date("!%b %d", (today - math.floor((view.days - 1) / 2)) * 86400))
    c.chartEnd:SetText(date("!%b %d", today * 86400))
    c.pointCount:SetText(#data .. (#data == 1 and " day sampled" or " days sampled"))
    c.chartLow:SetText("")
    c.chartHigh:SetText("")
    if #data == 0 then
        local empty = itemID and "Scan this item to start its price history." or "No item price history to show."
        if itemID and Addon.BoundFishingCatches[itemID] then empty = "This catch cannot be auctioned." end
        c.chartEmpty:SetText(empty)
        return
    end
    c.chartEmpty:SetText("")
    local minPrice, maxPrice = data[1].price, data[1].price
    for _, point in ipairs(data) do
        minPrice = math.min(minPrice, point.price)
        maxPrice = math.max(maxPrice, point.price)
    end
    c.chartHigh:SetText(money(maxPrice))
    if minPrice ~= maxPrice then c.chartLow:SetText(money(minPrice)) end
    local previousX, previousY
    for index, point in ipairs(data) do
        local x = 81 + 414 * (point.day - today + view.days - 1) / (view.days - 1)
        local y = maxPrice == minPrice and 58 or 27 + 62 * (point.price - minPrice) / (maxPrice - minPrice)
        local mark = c.marks[index]
        if not mark then
            mark = CreateFrame("Button", nil, c.chart)
            mark:SetSize(10, 10)
            local dot = mark:CreateTexture(nil, "OVERLAY")
            dot:SetColorTexture(0.41, 0.89, 0.67)
            dot:SetSize(5, 5)
            dot:SetPoint("CENTER")
            mark:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_TOP")
                GameTooltip:SetText(date("!%b %d, %Y", self.day * 86400) .. " UTC")
                GameTooltip:AddLine(money(self.price) .. " per item", 1, 1, 1)
                GameTooltip:Show()
            end)
            local function hideTooltip(self)
                if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
            end
            mark:SetScript("OnLeave", hideTooltip)
            mark:SetScript("OnHide", hideTooltip)
            c.marks[index] = mark
        end
        mark:ClearAllPoints()
        mark:SetPoint("CENTER", c.chart, "BOTTOMLEFT", x, y)
        mark.day, mark.price = point.day, point.price
        mark:Show()
        if previousX then
            local line = c.lines[index]
            if not line then
                line = c.chart:CreateLine(nil, "ARTWORK")
                line:SetColorTexture(0.33, 0.71, 0.57)
                line:SetThickness(2)
                c.lines[index] = line
            end
            line:SetStartPoint("BOTTOMLEFT", c.chart, previousX, previousY)
            line:SetEndPoint("BOTTOMLEFT", c.chart, x, y)
            line:Show()
        end
        previousX, previousY = x, y
    end
end

local function recipeTargets(recipe, crafts, targets)
    if recipe.output then targets[recipe.output] = targets[recipe.output] or 1 end
    for _, reagent in ipairs(recipe.reagents) do
        local units = reagent.count * crafts
        targets[reagent.id] = math.max(targets[reagent.id] or 0, units)
    end
    return targets
end

local function scanLearned()
    local targets, crafts = {}, readBatch()
    for _, recipe in pairs(Addon.Recipes()) do
        if recipe.output and Addon.RecipeKnowledge(recipe) == true then recipeTargets(recipe, crafts, targets) end
    end
    start(targets)
end

local function scanRecipeList()
    local targets, crafts = {}, readBatch()
    for _, recipe in ipairs(controls.filteredRecipes) do recipeTargets(recipe, crafts, targets) end
    start(targets)
end

local function selectMaterial(id)
    controls.materialID = id
    refresh()
end

local function showMaterials(c, recipe, lines, book, now)
    if c.materialRecipe ~= recipe then
        c.materialRecipe = recipe
        c.materialID = nil
        c.materialScroll:SetVerticalScroll(0)
    end
    local selected
    for index, line in ipairs(lines) do
        local row = pricedItemRow(c.materialRows, index, c.materialContent)
        if not row.unit then
            row.onSelect = selectMaterial
            row.name:SetWidth(190)
            row.unit = label(row, 232, 3, 98)
            row.unit:SetJustifyH("RIGHT")
        end
        if row.itemID ~= line.id and GameTooltip:IsOwned(row) then GameTooltip:Hide() end
        row.itemID = line.id
        updateFavoriteStar(row)
        local quote = quoteFor(book, line.id, true)
        local name = Addon.ItemName(line.id)
        local red, green, blue = priceColor(quote and quote.at, now)
        row.icon:SetTexture(Addon.ItemIcon(line.id))
        row.name:SetText(("%d x %s"):format(line.quantity, name))
        row.unit:SetTextColor(red, green, blue)
        row.unit:SetText(money(quote and quote.price))
        row.price:SetTextColor(red, green, blue)
        row.price:SetText(line.cost and money(line.cost) or line.reason)
        row.selection:SetShown(line.id == c.materialID)
        row:Show()
        if line.id == c.materialID then selected = name end
    end
    for index = #lines + 1, #c.materialRows do c.materialRows[index]:Hide() end
    c.materialContent:SetHeight(math.max(61, #lines * 19))
    c.materialTitle:SetText(selected or (#lines > 0 and "Select or hover over a reagent for scan details." or ""))
    c.materialQuote:SetText(selected and showQuote(quoteFor(book, c.materialID, true), now) or "")
end

local function showRecipe(book, recipe, now)
    if not recipe then
        controls.result:SetText("Select a recipe.")
        showMaterials(controls, nil, {}, book, now)
        controls.detailNote:SetText("")
        return
    end
    local cut = Market.FACTION_CUT
    local lost = tonumber(controls.lost:GetText()) or 0
    local result = Market.Estimate(book, recipe, readBatch(), cut, lost)
    local output = quoteFor(book, recipe.output, true)
    local outputAt = output and output.at
    local deposit
    if Scan.open and output and output.commodity and C_AuctionHouse.CalculateCommodityDeposit then
        local ok, amount = pcall(C_AuctionHouse.CalculateCommodityDeposit, recipe.output, 1, result.quantity)
        if ok then deposit = amount end
    end
    controls.result:SetText(table.concat({
        ("Output: %d  |  Gross at lowest buyout: %s"):format(result.quantity, pricedMoney(result.gross, outputAt, now)),
        ("AH cut (%d%%): %s  |  Revenue: %s"):format(cut,
            pricedMoney(result.fee, outputAt, now), pricedMoney(result.net, outputAt, now)),
        ("Reagents: %s  |  Batch profit: %s  |  Unit profit: %s"):format(
            pricedMoney(result.cost, result.costAt, now), pricedMoney(result.profit, result.profitAt, now),
            pricedMoney(result.unitProfit, result.profitAt, now)),
        ("Break-even each: %s  |  2h deposit: %s"):format(
            pricedMoney(result.breakEven, result.costAt, now), money(deposit)),
    }, "\n"))
    showMaterials(controls, recipe, result.lines, book, now)
    local note = result.note
    if result.profitAt and now - result.profitAt > Market.FRESH_SECONDS then
        note = "Saved estimate  |  Oldest scan: " .. scanTime(result.profitAt, now)
    end
    controls.detailNote:SetText(note or "Profit assumes the batch sells. A successful sale refunds the listing deposit.")
end

local sortLabels = {
    requirement = "Requirement", price = "Price", revenue = "Revenue",
    profit = "Batch profit", unitProfit = "Unit profit", average = "Average price", units = "Available units",
}

local function listSort()
    return view.mode == "watch" and view.watchSort or view.recipeSort
end

local function sortMenu(buttonFrame)
    local order = listSort()
    MenuUtil.CreateContextMenu(buttonFrame, function(_, menu)
        menu:CreateTitle("Sort by")
        local choices = view.mode == "watch" and { "requirement", "price", "average", "units", "revenue" }
            or { "requirement", "price", "revenue", "profit", "unitProfit" }
        for _, key in ipairs(choices) do
            menu:CreateRadio(sortLabels[key], function(value) return order.key == value end, function(value)
                order.key, view.offset = value, 0
                refresh()
            end, key)
        end
        menu:CreateDivider()
        menu:CreateRadio("Highest first", function() return not order.ascending end, function()
            order.ascending, view.offset = false, 0
            refresh()
        end)
        menu:CreateRadio("Lowest first", function() return order.ascending == true end, function()
            order.ascending, view.offset = true, 0
            refresh()
        end)
    end)
end

local function openRelatedItem(id)
    view.relatedItem = id
    refresh()
end

local function showUses(c, id, book, now)
    if c.useItem ~= id then
        c.useItem = id
        c.usesScroll:SetVerticalScroll(0)
    end
    local herb = id and Addon.Herbs[id]
    local targets = id and Addon.RecipeUses(id) or {}
    c.useTargets = targets
    local rows = {}
    for output in pairs(targets) do
        local quote = quoteFor(book, output)
        local price = quote and money(quote.price) or "No scan"
        rows[#rows + 1] = { id = output, price = price, quote = quote, name = Addon.ItemName(output) }
    end
    table.sort(rows, function(a, b)
        if a.name == b.name then return a.id < b.id end
        return a.name < b.name
    end)
    for index, result in ipairs(rows) do
        local row = pricedItemRow(c.useRows, index, c.usesContent)
        if row.itemID ~= result.id and GameTooltip:IsOwned(row) then GameTooltip:Hide() end
        row.itemID = result.id
        row.onSelect = openRelatedItem
        row.openItem = true
        updateFavoriteStar(row)
        row.icon:SetTexture(Addon.ItemIcon(result.id))
        row.name:SetText(result.name)
        row.price:SetText(result.price)
        row.price:SetTextColor(priceColor(result.quote and result.quote.at, now))
        row:Show()
    end
    for index = #rows + 1, #c.useRows do c.useRows[index]:Hide() end
    c.uses:SetShown(herb ~= nil or #rows > 0)
    c.scanUses:SetEnabled(#rows > 0 and Scan.open and not Scan.job)
    c.emptyUses:SetShown(#rows == 0)
    c.usesContent:SetHeight(math.max(98, #rows * 19))
end

local function renderQueue(c)
    if not c.queue or not c.queue:IsShown() then return end
    local entries, lines = Scan.Queue() or {}, {}
    for index, entry in ipairs(entries) do
        local mode = entry.quick and "Quick" or "Detailed"
        lines[#lines + 1] = ("%d. %s  (%d items, %s)"):format(index, entry.name, entry.count, mode)
    end
    c.queueEntries:SetText(#lines > 0 and table.concat(lines, "\n") or "No scans queued.")
    c.queueEntries:GetParent():SetHeight(math.max(91, c.queueEntries:GetStringHeight() + 4))
    c.queueRun:SetEnabled(#entries > 0 and Scan.open and not Scan.job)
    c.queueRemove:SetEnabled(#entries > 0)
    c.queueClear:SetEnabled(#entries > 0)
end

local function displayTrend(row, baseline, price)
    row.priceBaseline = baseline
    local arrow = row.trend
    local changed = baseline and price ~= baseline.price
    arrow:SetShown(changed == true)
    if not changed then return end
    local up = price > baseline.price
    if arrow.up == up then return end
    arrow.up = up
    local point = up and -2 or -12
    local shoulder = up and -6 or -8
    local tail = up and -12 or -2
    arrow.stem:SetStartPoint("TOPLEFT", arrow, 6, point)
    arrow.stem:SetEndPoint("TOPLEFT", arrow, 6, tail)
    arrow.left:SetStartPoint("TOPLEFT", arrow, 6, point)
    arrow.left:SetEndPoint("TOPLEFT", arrow, 2, shoulder)
    arrow.right:SetStartPoint("TOPLEFT", arrow, 6, point)
    arrow.right:SetEndPoint("TOPLEFT", arrow, 10, shoulder)
    local red, green, blue = 0.48, 0.86, 0.63
    if not up then red, green, blue = 0.98, 0.48, 0.45 end
    arrow.stem:SetColorTexture(red, green, blue)
    arrow.left:SetColorTexture(red, green, blue)
    arrow.right:SetColorTexture(red, green, blue)
end

local function layoutList(c, watch)
    if c.watchLayout == watch then return end
    c.watchLayout = watch
    c.requirementHeading:ClearAllPoints()
    c.requirementHeading:SetPoint("TOPLEFT", watch and 168 or 320, -90)
    c.priceHelp:ClearAllPoints()
    c.priceHelp:SetPoint("TOPLEFT", watch and 241 or 377, -86)
    c.averageHeading:SetShown(watch)
    c.unitsHeading:SetShown(watch)
    for _, row in ipairs(c.rows) do
        row.name:SetWidth(watch and 112 or 250)
        row.requirement:ClearAllPoints()
        row.requirement:SetPoint("TOPLEFT", watch and 163 or 315, -5)
        row.price:ClearAllPoints()
        row.price:SetPoint("TOPLEFT", watch and 236 or 372, -5)
        row.average:SetShown(watch)
        row.units:SetShown(watch)
    end
end

local function render()
    if not window or not window:IsShown() or not MarketLedgerDB then return end
    local c = controls
    c.activeJob, c.auctionOpen = Scan.job, Scan.open
    local watch = view.mode == "watch"
    layoutList(c, watch)
    local volumeFilter = watch and view.volumeFilter
    local lotSize = MarketLedgerDB.watchUnits
    local learnedItems = not watch and view.recipeKnowledge == "items"
    local favoriteRecipes = not watch and view.recipeKnowledge == "favorites"
    local removedItems = watch and view.category == "removed"
    local removedRecipes = not watch and view.recipeKnowledge == "removed"
    local group = view.category == "cooking" and view.cookingGroup or view.alchemyGroup
    local entries = watch and watchIDs(view.category, group) or Addon.Recipes()
    local filter = c.filter:GetText():lower()
    local book = Market.GetBook() or {}
    local now = GetServerTime()
    local lastScan = Market.LastScanAt(book)
    c.lastScan:SetText(lastScan and ("Last scan  " .. scanTime(lastScan, now)) or "Last scan  --")
    local order = listSort()
    local showUnitProfit = not watch and order.key == "unitProfit"
    local showBatchProfit = not watch and order.key == "profit"
    local showProfit = showUnitProfit or showBatchProfit
    local showRevenue = order.key == "revenue"
    local batch = readBatch()
    local lost = tonumber(c.lost:GetText()) or 0
    local ids, visible, bestByOutput, filteredRecipes = {}, {}, {}, {}
    local hasLearnedItems = false
    for key, data in pairs(entries) do
        local id = watch and key or data.output
        local learnedItem = learnedItems and id and Addon.RecipeKnowledge(data) == true
        if learnedItem then hasLearnedItems = true end
        local name = (watch or learnedItem) and Addon.ItemName(id) or data.name
        local matchesName = filter == "" or name:lower():find(filter, 1, true)
            or tostring(id) == filter or tostring(key) == filter
        local matchesProfession = watch or learnedItems or not view.profession or data.profession == view.profession
        local learned = learnedItem and true or nil
        if not watch and not learnedItems and matchesName and matchesProfession then
            learned = Addon.RecipeKnowledge(data)
        end
        local matchesKnowledge = watch or learnedItem or view.recipeKnowledge == "all"
            or favoriteRecipes and isFavorite(id, data.spellID)
            or removedRecipes and wasFavorite(id, data.spellID)
            or view.recipeKnowledge == "learned" and learned == true
            or view.recipeKnowledge == "missing" and learned == false
            or view.recipeKnowledge == "unchecked" and learned == nil
        local latestQuote = quoteFor(book, id, not watch)
        local matchesVolume = not volumeFilter or (latestQuote and latestQuote.units >= lotSize)
        if matchesName and matchesProfession and matchesKnowledge and matchesVolume then
            if not watch then filteredRecipes[#filteredRecipes + 1] = data end
            local herb = watch and Addon.Herbs[id] ~= nil
            local requirement
            if not watch then requirement = data.skill
            elseif herb then requirement = Addon.HerbSkills[id]
            else requirement = Addon.RequiredLevel(id) end
            local price = latestQuote and latestQuote.price
            local detail = watch and quoteFor(book, id, true) or nil
            local lotCost = watch and Market.BuyCost(detail, lotSize) or nil
            local revenueTotal, revenueUnits = price, 1
            if volumeFilter then revenueTotal, revenueUnits = lotCost, lotSize end
            local revenue = revenueTotal and (revenueTotal - Market.SaleFee(revenueTotal, Market.FACTION_CUT)) / revenueUnits
            local estimate = (showProfit or learnedItems) and Market.Estimate(book, data, batch, Market.FACTION_CUT, lost)
            local entry = {
                id = id, key = key, name = name, herb = herb, requirement = requirement,
                price = price, revenue = revenue, learned = learned, quote = latestQuote,
                units = latestQuote and latestQuote.units, average = lotCost and lotCost / lotSize,
                averageAt = lotCost and detail.at or nil,
                profit = estimate and estimate.profit or nil, unitProfit = estimate and estimate.unitProfit or nil,
                profitAt = estimate and estimate.profitAt or nil,
            }
            if learnedItems then
                local previous = bestByOutput[id]
                local profit = entry.unitProfit or -math.huge
                local previousProfit = previous and (previous.unitProfit or -math.huge)
                if not previous or profit > previousProfit
                    or profit == previousProfit and tostring(key) < tostring(previous.key) then
                    bestByOutput[id] = entry
                end
            else
                ids[#ids + 1] = entry
                visible[key] = 1
            end
        end
    end
    for _, entry in pairs(bestByOutput) do
        ids[#ids + 1] = entry
        visible[entry.key] = 1
    end
    table.sort(ids, function(a, b)
        if order.key == "requirement" and a.herb ~= b.herb then return a.herb end
        local first, second = a[order.key], b[order.key]
        if first ~= second then
            if first == nil then return false end
            if second == nil then return true end
            if order.ascending then return first < second end
            return first > second
        end
        if a.name == b.name then return tostring(a.key) < tostring(b.key) end
        return a.name < b.name
    end)
    local selectedKey
    if watch then selectedKey = view.watchID else selectedKey = view.recipeKey end
    if not visible[selectedKey] then
        selectedKey = ids[1] and ids[1].key
        if watch then view.watchID = selectedKey else view.recipeKey = selectedKey end
    end
    local selectedRecipe
    if not watch and selectedKey then selectedRecipe = entries[selectedKey] end
    local relatedItem = watch and view.relatedItem or nil
    local id = watch and (relatedItem or selectedKey) or (selectedRecipe and selectedRecipe.output)
    c.selectedRecipe = selectedRecipe
    local maxOffset = math.max(0, #ids - #c.rows)
    local offset = math.max(0, math.min(view.offset or 0, maxOffset))
    if view.scrollToSelection then
        view.scrollToSelection = nil
        for index, entry in ipairs(ids) do
            if entry.key == selectedKey then
                offset = math.min(index - 1, maxOffset)
                break
            end
        end
    end
    view.offset = offset
    c.syncingScrollbar = true
    if c.scrollMax ~= maxOffset then
        c.scrollMax = maxOffset
        c.scrollbar:SetMinMaxValues(0, math.max(1, maxOffset))
        if maxOffset > 0 then
            c.scrollThumb:SetHeight(math.max(18, c.scrollbar:GetHeight() * #c.rows / #ids))
        end
    end
    c.scrollbar:SetShown(maxOffset > 0)
    if c.scrollbar:GetValue() ~= offset then c.scrollbar:SetValue(offset) end
    c.syncingScrollbar = false
    for index, row in ipairs(c.rows) do
        local entry = ids[offset + index]
        row:SetShown(entry ~= nil)
        if entry then
            if row.entryKey ~= entry.key and GameTooltip:IsOwned(row) then GameTooltip:Hide() end
            row.itemID = entry.id
            row.entryKey = entry.key
            row.spellID = not watch and entries[entry.key].spellID or nil
            updateFavoriteStar(row)
            local texture = watch and Addon.ItemIcon(entry.id) or recipeIcon(entries[entry.key])
            row.icon:SetTexture(texture)
            local shade = entry.learned == false and 0.55 or 1
            row.name:SetTextColor(shade, shade, shade)
            row.icon:SetDesaturated(entry.learned == false)
            row.name:SetText(entry.name)
            local req = entry.requirement and tostring(entry.requirement) or "--"
            if entry.requirement and watch and view.category == "all" then
                req = (entry.herb and "H" or "L") .. req
            end
            row.profitAt = showProfit and entry.profitAt or nil
            row.lotPrice, row.lotAt = entry.average, entry.averageAt
            row.lotUnits = lotSize
            local timestamp = entry.quote and entry.quote.at
            local valueAt = timestamp
            if showProfit then valueAt = entry.profitAt end
            local amount = entry.price
            if watch and showRevenue then
                row.requirement:SetText(money(entry.revenue))
                local revenueAt = timestamp
                if volumeFilter then revenueAt = entry.averageAt end
                row.requirement:SetTextColor(priceColor(revenueAt, now))
            else
                row.requirement:SetText(req)
                row.requirement:SetTextColor(shade, shade, shade)
            end
            if showProfit then amount = entry[order.key]
            elseif showRevenue and not watch then amount = entry.revenue end
            row.price:SetTextColor(priceColor(valueAt, now))
            row.price:SetText(money(amount))
            if watch then
                local units = entry.units and tostring(entry.units) or "--"
                if entry.units and not entry.quote.complete then units = units .. "+" end
                row.units:SetText(units)
                row.units:SetTextColor(priceColor(timestamp, now))
                row.average:SetText(money(entry.average))
                row.average:SetTextColor(priceColor(entry.averageAt, now))
                displayTrend(row, Market.PriceDayBaseline(book[entry.id], entry.quote, now), entry.price)
            else
                displayTrend(row, nil)
            end
            row.selection:SetShown(entry.key == selectedKey)
        end
    end
    local emptyList = learnedItems and not hasLearnedItems and "Sync a profession first" or "No matching items"
    if watch and view.category == "favorites" and not next(MarketLedgerDB.favorites) then
        emptyList = "No favorites yet"
    elseif (removedItems or removedRecipes) and filter == "" then
        emptyList = "No removed favorites"
    elseif favoriteRecipes and filter == "" and not view.profession then
        emptyList = "No favorite recipes yet"
    elseif volumeFilter then
        emptyList = ("No items with %d+ units"):format(lotSize)
    end
    c.listCount:SetText(#ids == 0 and emptyList or
        ("%d-%d of %d"):format(offset + 1, math.min(offset + #c.rows, #ids), #ids))
    c.up:SetEnabled(offset > 0)
    c.down:SetEnabled(offset < maxOffset)
    c.title:SetText(selectedRecipe and selectedRecipe.name or (id and Addon.ItemName(id) or "No item selected"))
    local farmSource = id and Addon.HerbSources[id] or nil
    c.farm:SetText(farmSource and ("Farm: " .. farmSource) or "")
    c.farm:SetShown(farmSource ~= nil)
    if c.quotePadded ~= (farmSource ~= nil) then
        c.quotePadded = farmSource ~= nil
        c.quote:ClearAllPoints()
        c.quote:SetPoint("TOPLEFT", 12, c.quotePadded and -54 or -42)
    end
    c.titleIcon:SetShown(id ~= nil or selectedRecipe ~= nil)
    if selectedRecipe then c.titleIcon:SetTexture(recipeIcon(selectedRecipe))
    elseif id then c.titleIcon:SetTexture(Addon.ItemIcon(id)) end
    c.titleButton.itemID = id
    c.titleButton.spellID = selectedRecipe and selectedRecipe.spellID
    c.favoriteButton:SetShown(id ~= nil or c.titleButton.spellID ~= nil)
    c.favoriteButton:SetText(isFavorite(id, c.titleButton.spellID) and "Unfavorite" or
        (wasFavorite(id, c.titleButton.spellID) and "Restore favorite" or "Add favorite"))
    c.watchFavoriteAction:SetShown(watch and (view.category == "favorites" or removedItems))
    c.watchFavoriteAction:SetText(removedItems and "Restore favorite" or "Remove favorite")
    c.watchFavoriteAction:SetEnabled(watch and not relatedItem and id ~= nil)
    c.backToItem:SetShown(relatedItem ~= nil)
    c.link:SetEnabled(id ~= nil)
    c.watchTabs:SetShown(watch)
    for key, tab in pairs(c.watchCategoryButtons) do
        tab:SetEnabled(key ~= view.category)
    end
    c.removedFavorites:SetEnabled(not (removedItems or removedRecipes))
    local favoritesActive = watch and view.category == "favorites" or favoriteRecipes
    c.favorites:SetText(favoritesActive and "Favorites: On" or "Favorites")
    c.recipeTabs:SetShown(not watch)
    c.profession:SetShown(not watch)
    c.profession:SetText(not learnedItems and Addon.Professions[view.profession] or "All professions")
    c.profession:SetEnabled(not learnedItems)
    c.learnedItems:SetShown(not watch)
    c.learnedItems:SetEnabled(not learnedItems)
    c.allRecipes:SetEnabled(view.recipeKnowledge ~= "all")
    c.notLearned:SetEnabled(view.recipeKnowledge ~= "missing")
    c.learnedRecipes:SetEnabled(view.recipeKnowledge ~= "learned")
    c.uncheckedRecipes:SetEnabled(view.recipeKnowledge ~= "unchecked")
    c.alchemyTypes:SetShown(watch and view.category == "alchemy")
    c.cookingTypes:SetShown(watch and view.category == "cooking")
    c.volumeFilter:SetShown(watch)
    c.volumeFilter:SetText(volumeFilter and "Min units: On" or "Min units")
    c.volumeUnits:SetShown(watch)
    for group, tab in pairs(c.alchemyTabs) do tab:SetEnabled(group ~= view.alchemyGroup) end
    for group, tab in pairs(c.cookingTabs) do tab:SetEnabled(group ~= view.cookingGroup) end
    c.sort:SetText(sortLabels[order.key])
    local requirementHeading = (not watch or view.category == "plants") and "SKILL"
        or (view.category == "all" and "REQ." or "LVL")
    if watch and showRevenue then requirementHeading = "REVENUE" end
    c.requirementHeading:SetText(muted .. requirementHeading .. reset)
    c.valueHeading:SetText(muted .. (watch and "LOWEST" or (showUnitProfit and "UNIT PROFIT" or
        (showBatchProfit and "BATCH PROFIT" or (showRevenue and "REVENUE" or "PRICE EACH")))) .. reset)
    local faction = UnitFactionGroup("player") or "Faction"
    c.market:SetText(faction .. " AH (5%)")
    c.watch:SetEnabled(not watch)
    c.recipes:SetEnabled(watch)
    c.batch:SetShown(not watch)
    c.watchTools:SetShown(watch)
    c.import:SetShown(not watch)
    c.manual:SetShown(not watch)
    c.scanList:SetShown(watch)
    c.quickPrices:SetShown(watch)
    local scanTargets = watch and watchScanTargets(visible) or {}
    c.scanList:SetEnabled(next(scanTargets) ~= nil and Scan.open and not Scan.job)
    c.quickPrices:SetEnabled(next(scanTargets) ~= nil and Scan.open and not Scan.job and Scan.SupportsQuick())
    c.queueQuick:SetEnabled(watch and next(scanTargets) ~= nil and Scan.SupportsQuick())
    c.scanAll:SetShown(watch and not Scan.job)
    c.scanAll:SetEnabled(Scan.open and not Scan.job)
    c.scanLearned:SetShown(learnedItems)
    c.scanLearned:SetEnabled(hasLearnedItems and Scan.open and not Scan.job)
    c.filteredRecipes = filteredRecipes
    c.scanRecipeList:SetShown(not watch and not Scan.job)
    c.scanRecipeList:SetEnabled(#filteredRecipes > 0 and Scan.open and not Scan.job)
    c.craftRecipeState:SetShown(not learnedItems)
    c.scanTargets = scanTargets
    c.scan:SetText(watch and "Scan item" or "Scan recipe")
    local boundCatch = id and Addon.BoundFishingCatches[id]
    local canScan = (id ~= nil and not boundCatch) or (selectedRecipe ~= nil and #selectedRecipe.reagents > 0)
    c.scan:SetEnabled(canScan and Scan.open and not Scan.job)
    c.stop:SetShown(Scan.job ~= nil)
    c.status:SetText(Scan.message or "Open the Auction House to scan. Saved prices are available here anytime.")
    local item = id and book[id]
    c.quote:SetText(boundCatch and "Binds when picked up" or
        (selectedRecipe and not id and "No separate auctionable output" or showQuote(Market.PriceQuote(item), now)))
    c.volumeQuote:SetShown(watch and id ~= nil)
    if watch and id then
        local detail = quoteFor(book, id, true)
        local cost = Market.BuyCost(detail, lotSize)
        c.volumeQuote:SetText(cost and ("Average to buy %d: %s each  |  %s"):format(lotSize,
            pricedMoney(cost / lotSize, detail.at, now), scanTime(detail.at, now))
            or ("Run a detailed scan to price %d units."):format(lotSize))
    end
    drawChart(item, now, id)
    if watch then
        local record, key = Addon.RecipeForItem(id)
        c.watchRecipeKey = key
        c.openRecipe:SetShown(record ~= nil)
        c.watchRecipeState:SetText(recipeState(record))
        showUses(c, id, book, now)
    else
        local professionName = selectedRecipe and Addon.Professions[selectedRecipe.profession]
        local skill = selectedRecipe and selectedRecipe.skill
        c.craftRecipeState:SetText(recipeState(selectedRecipe))
        c.craftSkill:SetText(professionName and (professionName .. (skill and (" " .. skill) or "")) or "")
        showRecipe(book, selectedRecipe, now)
    end
    renderQueue(c)
end

local function setMode(mode)
    view.mode, view.offset = mode, 0
    view.relatedItem = nil
    controls.filter:SetText("")
    refresh()
end

local function filterWatchlist(category)
    view.category, view.offset, view.watchID = category, 0, nil
    view.relatedItem = nil
    controls.filter:SetText("")
    refresh()
end

local function showRemovedFavorites()
    if view.mode == "watch" then
        filterWatchlist("removed")
    else
        view.recipeKnowledge, view.profession, view.offset = "removed", nil, 0
        controls.filter:SetText("")
        refresh()
    end
end

local function toggleFavoritesFilter()
    local filter = controls.filter
    local search = ""
    if view.mode == "watch" then
        view.relatedItem = nil
        if view.category == "favorites" then
            local previous = view.watchBeforeFavorites
            view.category, view.watchID, search = previous.category, previous.item, previous.search
        else
            view.watchBeforeFavorites = { category = view.category, item = view.watchID, search = filter:GetText() }
            view.category, view.watchID = "favorites", nil
        end
    elseif view.recipeKnowledge == "favorites" then
        local previous = view.recipesBeforeFavorites
        view.recipeKnowledge, view.profession = previous.knowledge, previous.profession
        view.recipeSort, view.recipeKey, search = previous.sort, previous.recipe, previous.search
    else
        view.recipesBeforeFavorites = {
            knowledge = view.recipeKnowledge, profession = view.profession,
            sort = view.recipeSort, recipe = view.recipeKey, search = filter:GetText(),
        }
        view.recipeKnowledge, view.profession = "favorites", nil
        view.recipeSort = { key = "unitProfit", ascending = false }
    end
    view.offset = 0
    filter:SetText(search)
    refresh()
end

local function pin()
    local input = controls.pin:GetText()
    local id = tonumber(input:match("item:(%d+)") or input:match("^%s*(%d+)%s*$"))
    if not id or id < 1 or id > 2147483647 then
        setStatus("Enter a numeric item ID or paste an item link.")
        return
    end
    MarketLedgerDB.pins[id] = true
    view.relatedItem = nil
    view.watchID, view.offset, view.category = id, 0, "all"
    controls.filter:SetText("")
    controls.pin:SetText("")
    controls.pin:ClearFocus()
    setStatus("Added " .. Addon.ItemName(id) .. " to the watchlist.")
end

local function openRecipeForm()
    local c = controls
    if not c.recipeForm then
        local form = panel(window, RIGHT_X + 7, 185, 516, 220)
        form:SetFrameStrata("FULLSCREEN_DIALOG")
        form:EnableMouse(true)
        c.recipeForm = form
        label(form, 14, 14, 450, "GameFontNormalLarge"):SetText("Add a recipe")
        label(form, 14, 45, 202):SetText("Output item ID or link")
        local output = box(form, 16, 62, 210, "", 130, false)
        label(form, 247, 45, 66):SetText("Yield")
        local yield = box(form, 247, 62, 60, "1", 3, true)
        local groupNames = { { label = "Alchemy" }, { label = "Transmute", key = "transmutes" },
            { label = "Cooking", key = "meals" } }
        local group = groupNames[1]
        button(form, group.label, 320, 62, 139, function(groupButton)
            MenuUtil.CreateContextMenu(groupButton, function(_, menu)
                for _, option in ipairs(groupNames) do
                    menu:CreateRadio(option.label, function(choice) return group == choice end, function(choice)
                        group = choice
                        groupButton:SetText(choice.label)
                    end, option)
                end
            end)
        end)
        label(form, 14, 99, 470):SetText("Ingredient IDs and quantities (example: 2447:2, 3371:1)")
        local ingredients = box(form, 16, 119, 467, "", 350, false)
        local errorText = label(form, 14, 151, 470)
        button(form, "Cancel", 270, 178, 90, function() form:Hide() end)
        button(form, "Save recipe", 365, 178, 117, function()
            local text = output:GetText()
            local id = tonumber(text:match("item:(%d+)") or text:match("^%s*(%d+)%s*$"))
            local record, reason = Addon.SaveManualRecipe(id, tonumber(yield:GetText()), ingredients:GetText(), group.key)
            if not record then
                errorText:SetText(reason)
                return
            end
            output:SetText("")
            ingredients:SetText("")
            errorText:SetText("")
            form:Hide()
            view.recipeKey, view.recipeKnowledge, view.profession = "item:" .. id, "all", nil
            view.scrollToSelection = true
            controls.filter:SetText("")
            setStatus("Saved recipe for " .. record.name .. ".")
        end)
    end
    c.recipeForm:Show()
end

local function buildScanQueue(c, header)
    local queue = CreateFrame("Frame", nil, window, "BackdropTemplate")
    queue:SetPoint("TOPLEFT", RIGHT_X - 2, -182)
    queue:SetSize(527, 287)
    queue:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
    })
    queue:SetBackdropColor(0.095, 0.13, 0.19, 1)
    queue:SetBackdropBorderColor(0.32, 0.48, 0.60, 1)
    queue:SetFrameStrata("FULLSCREEN_DIALOG")
    queue:EnableMouse(true)
    queue:Hide()
    c.queue = queue
    button(header, "Scan queue", 365, 9, 114, function()
        queue:SetShown(not queue:IsShown())
        renderQueue(c)
    end)
    label(queue, 13, 14, 220, "GameFontNormalLarge"):SetText("Scan queue")
    button(queue, "Close", 442, 9, 69, function() queue:Hide() end)

    local function add(name, targets, quick)
        local ok, reason = Scan.QueueAdd(name, targets, quick)
        local message = ok and ("Queued " .. name .. ".") or reason
        c.queueMessage:SetText(message)
        setStatus(message)
    end
    button(queue, "Queue Cooking", 13, 46, 118, function()
        add("Cooking watchlist", watchScanTargets(watchIDs("cooking", "all")))
    end)
    button(queue, "Queue Alchemy", 135, 46, 118, function()
        add("Alchemy watchlist", watchScanTargets(watchIDs("alchemy", "all")))
    end)
    local function queueList(quick)
        local search = c.filter:GetText()
        local name, targets
        if view.mode == "watch" then
            local tab = c.watchCategoryButtons[view.category]
            local listName = tab and tab:GetText() or (view.category == "favorites" and "Favorites" or "Removed favorites")
            name, targets = ("Watchlist (%s)"):format(listName), c.scanTargets
        else
            local listName = view.recipeKnowledge == "favorites" and "Favorite recipes"
                or (view.recipeKnowledge == "removed" and "Removed favorite recipes" or "Recipes")
            name, targets = ("%s (%s)"):format(listName, c.profession:GetText()), {}
            local crafts = readBatch()
            for _, recipe in ipairs(c.filteredRecipes) do recipeTargets(recipe, crafts, targets) end
        end
        if search ~= "" then name = name .. " - " .. search end
        add(name, targets, quick)
    end
    local function queueSelected()
        if view.mode == "recipes" and c.selectedRecipe then
            add(c.selectedRecipe.name, recipeTargets(c.selectedRecipe, readBatch(), {}))
        elseif c.titleButton.itemID then
            local id = c.titleButton.itemID
            add(Addon.ItemName(id), { [id] = MarketLedgerDB.watchUnits })
        else
            local message = "Select an item or recipe first."
            c.queueMessage:SetText(message)
            setStatus(message)
        end
    end
    local function queueDetailedList() queueList(false) end
    local listButton = button(header, "Queue list", 167, 9, 86, queueDetailedList)
    local selectedButton = button(header, "Queue selected", 257, 9, 104, queueSelected)
    explain(listButton, "Queue list", "Save the current filtered list to scan later at the Auction House.")
    explain(selectedButton, "Queue selected", "Save the selected item or recipe to scan later at the Auction House.")
    button(queue, "Queue current list", 257, 46, 137, queueDetailedList)
    button(queue, "Queue selected", 398, 46, 114, queueSelected)
    c.queueQuick = button(queue, "Queue quick prices", 13, 77, 149, function()
        if view.mode == "watch" then queueList(true) end
    end)
    explain(c.queueQuick, "Queue quick prices", "Save this filtered Watchlist or Favorites view for a quick price scan at the Auction House.")
    label(queue, 170, 84, 337):SetText("Shared items use a detailed scan when needed.")

    local list = CreateFrame("ScrollFrame", nil, queue, "UIPanelScrollFrameTemplate")
    list:SetPoint("TOPLEFT", 13, -110)
    list:SetSize(474, 91)
    local content = CreateFrame("Frame", nil, list)
    content:SetSize(472, 91)
    list:SetScrollChild(content)
    c.queueEntries = label(content, 0, 0, 470)
    c.queueEntries:SetSpacing(4)
    c.queueMessage = label(queue, 13, 212, 495)
    c.queueMessage:SetText("The queue is saved. Open the Auction House when you're ready to run it.")
    c.queueRun = button(queue, "Run queue", 13, 241, 97, function()
        local ok, reason = Scan.RunQueue()
        if ok then queue:Hide() else c.queueMessage:SetText(reason) end
    end)
    c.queueRemove = button(queue, "Remove last", 292, 241, 104, function()
        local entries = Scan.Queue()
        if entries and #entries > 0 then table.remove(entries) end
        renderQueue(c)
    end)
    c.queueClear = button(queue, "Clear queue", 401, 241, 111, function()
        local entries = Scan.Queue()
        if entries then for index = #entries, 1, -1 do entries[index] = nil end end
        renderQueue(c)
    end)
end

local function build()
    local c = { rows = {}, lines = {}, marks = {}, useRows = {}, materialRows = {} }
    controls = c
    window = CreateFrame("Frame", "MarketLedgerWindow", UIParent, "BackdropTemplate")
    window:Hide()
    window:SetSize(WINDOW_WIDTH, 630)
    local screenWidth = UIParent:GetWidth()
    if screenWidth > 12 and screenWidth < WINDOW_WIDTH + 12 then
        window:SetScale((screenWidth - 12) / WINDOW_WIDTH)
    end
    window:SetPoint("CENTER")
    window:SetFrameStrata("DIALOG")
    window:SetClampedToScreen(true)
    window:SetMovable(true)
    window:EnableMouse(true)
    window:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    window:SetBackdropColor(0.035, 0.052, 0.069, 0.98)
    window:SetBackdropBorderColor(0.22, 0.36, 0.37, 1)
    local header = CreateFrame("Frame", nil, window)
    header:SetPoint("TOPLEFT")
    header:SetSize(WINDOW_WIDTH - 49, 43)
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function() window:StartMoving() end)
    header:SetScript("OnDragStop", function() window:StopMovingOrSizing() end)
    label(header, 18, 12, 340, "GameFontNormalLarge"):SetText(accent .. "Market Ledger" .. reset)
    c.lastScan = label(header, 367, 16, WINDOW_WIDTH - 423)
    c.lastScan:SetJustifyH("RIGHT")

    local close = CreateFrame("Button", nil, window, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -5, -5)
    close:SetScript("OnClick", function() window:Hide() end)
    window:SetScript("OnHide", function()
        c.refreshTimer:Cancel()
        Scan.Cancel("Scan stopped when Market Ledger closed.")
    end)
    tinsert(UISpecialFrames, "MarketLedgerWindow")

    c.watch = button(window, "Watchlist", 18, 45, 93, function() setMode("watch") end)
    c.recipes = button(window, "Craft profit", 114, 45, 100, function() setMode("recipes") end)
    c.favorites = button(window, "Favorites", 218, 45, 99, toggleFavoritesFilter)
    c.removedFavorites = button(header, "Removed favorites", 483, 9, 133, showRemovedFavorites)
    c.watchTabs = CreateFrame("Frame", nil, window)
    c.watchTabs:SetPoint("TOPLEFT", 327, -45)
    c.watchTabs:SetSize(389, 24)
    c.watchCategoryButtons = {}
    local categoryX = 0
    for _, category in ipairs(watchCategories) do
        local key = category.key
        c.watchCategoryButtons[key] = button(c.watchTabs, category.name, categoryX, 0, category.width,
            function() filterWatchlist(key) end)
        categoryX = categoryX + category.width + 4
    end
    c.recipeTabs = CreateFrame("Frame", nil, window)
    c.recipeTabs:SetPoint("TOPLEFT", 327, -45)
    c.recipeTabs:SetSize(389, 24)
    local function filterKnowledge(key)
        view.recipeKnowledge, view.offset = key, 0
        refresh()
    end
    c.allRecipes = button(c.recipeTabs, "All recipes", 0, 0, 95, function() filterKnowledge("all") end)
    c.learnedRecipes = button(c.recipeTabs, "Learned", 99, 0, 80, function() filterKnowledge("learned") end)
    c.notLearned = button(c.recipeTabs, "Not learned", 183, 0, 107, function() filterKnowledge("missing") end)
    c.uncheckedRecipes = button(c.recipeTabs, "Unchecked", 294, 0, 95, function() filterKnowledge("unchecked") end)
    c.market = label(window, WINDOW_WIDTH - 149, 51, 130, "GameFontNormal")
    c.market:SetJustifyH("RIGHT")

    local left = panel(window, 18, 82, LEFT_WIDTH, 498)
    local right = panel(window, RIGHT_X, 82, 528, 498)
    c.profession = button(left, "All professions", 9, 42, 155, function(self)
        MenuUtil.CreateContextMenu(self, function(_, menu)
            menu:CreateButton("All professions", function() view.profession, view.offset = nil, 0; refresh() end)
            local choices = {}
            for id, name in pairs(Addon.Professions) do choices[#choices + 1] = { id = id, name = name } end
            table.sort(choices, function(a, b) return a.name < b.name end)
            for _, choice in ipairs(choices) do
                menu:CreateRadio(choice.name, function(id) return view.profession == id end, function(id)
                    view.profession, view.offset = id, 0
                    refresh()
                end, choice.id)
            end
        end)
    end)
    c.learnedItems = button(left, "Learned items", 170, 42, 119, function()
        view.recipeKnowledge, view.offset = "items", 0
        view.recipeSort.key, view.recipeSort.ascending = "unitProfit", false
        c.filter:SetText("")
        refresh()
    end)
    c.filter = box(left, 57, 12, 119, "", 70, false)
    c.sort = button(left, "", 184, 12, 105, sortMenu)
    c.volumeFilter = button(left, "Min units", 9, 36, 104, function()
        view.volumeFilter = not view.volumeFilter
        view.offset = 0
        refresh()
    end)
    c.volumeUnits = box(left, 121, 36, 72, tostring(MarketLedgerDB.watchUnits), WATCH_UNITS_DIGITS, true)
    c.volumeUnits:SetScript("OnEnterPressed", function(self)
        applyWatchUnits(self, true)
        self:ClearFocus()
    end)
    c.volumeUnits:SetScript("OnEditFocusLost", function(self) applyWatchUnits(self) end)
    c.volumeUnits:SetScript("OnEscapePressed", function(self)
        self:SetText(tostring(MarketLedgerDB.watchUnits))
        self:ClearFocus()
    end)
    label(left, 10, 17, 47):SetText("Filter")
    c.filter:SetScript("OnTextChanged", function()
        view.offset = 0
        view.relatedItem = nil
        refresh()
    end)
    c.alchemyTypes = CreateFrame("Frame", nil, left)
    c.alchemyTypes:SetPoint("TOPLEFT", 5, -61)
    c.alchemyTypes:SetSize(288, 24)
    c.alchemyTabs = {}
    local function subgroup(parent, tabs, key, text, x, width, field)
        tabs[key] = button(parent, text, x, 0, width, function()
            view[field], view.offset = key, 0
            refresh()
        end)
    end
    subgroup(c.alchemyTypes, c.alchemyTabs, "all", "All", 0, 31, "alchemyGroup")
    subgroup(c.alchemyTypes, c.alchemyTabs, "potions", "Potions", 32, 54, "alchemyGroup")
    subgroup(c.alchemyTypes, c.alchemyTabs, "elixirs", "Elixirs", 87, 49, "alchemyGroup")
    subgroup(c.alchemyTypes, c.alchemyTabs, "flasks", "Flasks", 137, 49, "alchemyGroup")
    subgroup(c.alchemyTypes, c.alchemyTabs, "transmutes", "Transmutes", 187, 100, "alchemyGroup")
    c.cookingTypes = CreateFrame("Frame", nil, left)
    c.cookingTypes:SetPoint("TOPLEFT", 5, -61)
    c.cookingTypes:SetSize(288, 24)
    c.cookingTabs = {}
    subgroup(c.cookingTypes, c.cookingTabs, "all", "All", 0, 47, "cookingGroup")
    subgroup(c.cookingTypes, c.cookingTabs, "fish", "Fish", 49, 56, "cookingGroup")
    subgroup(c.cookingTypes, c.cookingTabs, "meals", "Meals", 107, 62, "cookingGroup")
    subgroup(c.cookingTypes, c.cookingTabs, "ingredients", "Ingredients", 171, 90, "cookingGroup")
    label(left, 10, 90, 134):SetText(muted .. "ITEM" .. reset)
    c.requirementHeading = label(left, 168, 90, 68)
    c.requirementHeading:SetJustifyH("RIGHT")
    c.priceHelp = CreateFrame("Button", nil, left)
    c.priceHelp:SetSize(78, 17)
    c.valueHeading = label(c.priceHelp, 0, 4, 78)
    c.valueHeading:SetJustifyH("RIGHT")
    c.valueHeading:SetWordWrap(false)
    c.averageHeading = label(left, 334, 90, 70)
    c.averageHeading:SetJustifyH("RIGHT")
    c.averageHeading:SetText(muted .. "AVG EACH" .. reset)
    c.unitsHeading = label(left, 408, 90, 52)
    c.unitsHeading:SetJustifyH("RIGHT")
    c.unitsHeading:SetText(muted .. "UNITS" .. reset)
    local function scroll(delta)
        local offset = math.max(0, math.min((view.offset or 0) + delta, c.scrollMax or 0))
        if offset == view.offset then return end
        view.offset = offset
        refresh()
    end
    local function scrollWheel(_, delta) scroll(-delta * 3) end
    for index = 1, 15 do
        local row = CreateFrame("Button", nil, left)
        c.rows[index] = row
        row:SetPoint("TOPLEFT", 5, -(105 + (index - 1) * 24))
        row:SetSize(455, 23)
        row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
        row.selection = row:CreateTexture(nil, "BACKGROUND")
        row.selection:SetAllPoints()
        row.selection:SetColorTexture(0.11, 0.27, 0.25, 1)
        row.icon = itemIcon(row, 5, 2, 19)
        row.name = label(row, 48, 5, 104)
        row.name:SetWordWrap(false)
        row.requirement = label(row, 163, 5, 68)
        row.requirement:SetJustifyH("RIGHT")
        row.price = label(row, 236, 5, 77)
        row.price:SetJustifyH("RIGHT")
        row.star = favoriteStar(row, 26, 2)
        row.average = label(row, 329, 5, 70)
        row.average:SetJustifyH("RIGHT")
        row.units = label(row, 403, 5, 52)
        row.units:SetJustifyH("RIGHT")
        row.units:SetWordWrap(false)
        row.trend = CreateFrame("Frame", nil, row)
        row.trend:SetPoint("TOPLEFT", 315, -4)
        row.trend:SetSize(12, 14)
        row.trend.stem = row.trend:CreateLine(nil, "OVERLAY")
        row.trend.left = row.trend:CreateLine(nil, "OVERLAY")
        row.trend.right = row.trend:CreateLine(nil, "OVERLAY")
        row.trend.stem:SetThickness(1.5)
        row.trend.left:SetThickness(1.5)
        row.trend.right:SetThickness(1.5)
        row.star:EnableMouseWheel(true)
        row.star:SetScript("OnMouseWheel", scrollWheel)
        itemHover(row)
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        row:EnableMouseWheel(true)
        row:SetScript("OnMouseWheel", scrollWheel)
        row:SetScript("OnClick", function(self, mouseButton)
            if mouseButton == "RightButton" then
                toggleFavorite(self.itemID, self.spellID)
                return
            end
            if IsModifiedClick("CHATLINK") then
                linkItem(self.itemID)
                return
            end
            if view.mode == "watch" then
                view.watchID, view.relatedItem = self.itemID, nil
            else
                view.recipeKey = self.entryKey
            end
            refresh()
        end)
    end
    c.scrollbar = CreateFrame("Slider", "MarketLedgerListScrollbar", left)
    c.scrollbar:SetPoint("TOPLEFT", LEFT_WIDTH - 10, -105)
    c.scrollbar:SetSize(9, #c.rows * 24)
    c.scrollbar:SetOrientation("VERTICAL")
    c.scrollbar:SetValueStep(1)
    c.scrollbar:SetObeyStepOnDrag(true)
    c.scrollbar:EnableMouse(true)
    c.scrollbar:EnableMouseWheel(true)
    c.scrollbar:SetScript("OnMouseWheel", scrollWheel)
    local track = c.scrollbar:CreateTexture(nil, "BACKGROUND")
    track:SetAllPoints()
    track:SetColorTexture(0.13, 0.19, 0.21, 1)
    c.scrollThumb = c.scrollbar:CreateTexture(nil, "ARTWORK")
    c.scrollThumb:SetWidth(10)
    c.scrollThumb:SetColorTexture(0.43, 0.71, 0.61, 1)
    c.scrollbar:SetThumbTexture(c.scrollThumb)
    c.scrollbar:SetScript("OnValueChanged", function(_, value)
        if c.syncingScrollbar then return end
        scroll(math.floor(value + 0.5) - (view.offset or 0))
    end)
    left:EnableMouseWheel(true)
    left:SetScript("OnMouseWheel", scrollWheel)
    c.up = button(left, "Prev", 8, 470, 51, function() scroll(-#c.rows) end)
    c.down = button(left, "Next", LEFT_WIDTH - 58, 470, 51, function() scroll(#c.rows) end)
    c.listCount = label(left, 61, 475, LEFT_WIDTH - 122)
    c.listCount:SetJustifyH("CENTER")

    c.titleButton = CreateFrame("Button", nil, right)
    c.titleButton:SetSize(380, 31)
    c.titleButton:SetPoint("TOPLEFT", 12, -8)
    c.titleIcon = itemIcon(c.titleButton, 0, 0, 29)
    c.title = label(c.titleButton, 37, 5, 343, "GameFontNormalLarge")
    c.title:SetWordWrap(false)
    itemHover(c.titleButton)
    c.titleButton:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    c.titleButton:SetScript("OnClick", function(self, mouseButton)
        if mouseButton == "RightButton" then toggleFavorite(self.itemID, self.spellID)
        elseif IsModifiedClick("CHATLINK") then linkItem(self.itemID) end
    end)
    c.favoriteButton = button(right, "Add favorite", 400, 10, 114, function()
        toggleFavorite(c.titleButton.itemID, c.titleButton.spellID)
    end)
    c.farm = label(right, 12, 39, 505)
    c.farm:SetTextColor(0.74, 0.87, 0.78)
    c.farm:SetWordWrap(false)
    c.quote = label(right, 12, 42, 507)
    local actionsY = 70
    c.scan = button(right, "", 12, actionsY, 106, function()
        if view.mode == "watch" and c.titleButton.itemID then
            start({ [c.titleButton.itemID] = MarketLedgerDB.watchUnits })
        elseif c.selectedRecipe then start(recipeTargets(c.selectedRecipe, readBatch(), {})) end
    end)
    c.scanList = button(right, "Scan list", 122, actionsY, 106, function() start(c.scanTargets) end)
    c.quickPrices = button(right, "Quick prices", 233, actionsY, 114, function() start(c.scanTargets, true) end)
    c.scanAll = button(right, "Scan all", 446, actionsY, 69, function() start(watchScanTargets(watchIDs("all"))) end)
    c.import = button(right, "Sync recipe status", 122, actionsY, 132, function()
        local result, reason = Addon.SyncRecipes()
        if not result then setStatus(reason); return end
        if view.recipeKnowledge ~= "items" and view.recipeKnowledge ~= "favorites" and view.recipeKnowledge ~= "removed" then
            view.profession, view.recipeKnowledge, view.offset = result.profession, "all", 0
        end
        local name = Addon.Professions[result.profession]
        setStatus(("%s synced for this character. %d learned, %d not learned, %d unchecked."):format(
            name, result.learned, result.missing, result.unchecked))
    end)
    c.manual = button(right, "Add recipe", 258, actionsY, 90, openRecipeForm)
    c.link = button(right, "Link to chat", 352, actionsY, 91, function() linkItem(c.titleButton.itemID) end)
    c.scanRecipeList = button(right, "Scan list", 446, actionsY, 69, scanRecipeList)
    c.stop = button(right, "Stop", 446, actionsY, 69, function() Scan.Cancel() end)

    c.chart = panel(right, 12, 126, 504, 102)
    label(right, 12, 107, 325, "GameFontNormal"):SetText("Lowest buyout by day (UTC)")
    c.chartHigh = label(c.chart, 7, 8, 72)
    c.chartLow = label(c.chart, 7, 65, 72)
    c.chartEmpty = label(c.chart, 85, 38, 323)
    c.chartEmpty:SetJustifyH("CENTER")
    local axis = c.chart:CreateTexture(nil, "BORDER")
    axis:SetPoint("BOTTOMLEFT", 81, 24)
    axis:SetSize(415, 1)
    axis:SetColorTexture(0.27, 0.38, 0.40)
    c.chartStart = label(c.chart, 81, 83, 86)
    c.chartMiddle = label(c.chart, 252, 83, 86)
    c.chartMiddle:SetJustifyH("CENTER")
    c.chartEnd = label(c.chart, 410, 83, 86)
    c.chartEnd:SetJustifyH("RIGHT")
    c.range = button(right, "30 days", 433, 100, 82, function(self)
        view.days = view.days == 30 and 90 or 30
        self:SetText(view.days .. " days")
        refresh()
    end)
    c.pointCount = label(right, 12, 232, 240)
    c.watchTools = CreateFrame("Frame", nil, right)
    c.watchTools:SetAllPoints()
    c.volumeQuote = label(c.watchTools, 12, 281, 502)
    c.backToItem = button(c.watchTools, "Back to selection", 12, 252, 123, function()
        view.relatedItem = nil
        refresh()
    end)
    c.watchRecipeState = label(c.watchTools, 265, 232, 249)
    c.watchRecipeState:SetJustifyH("RIGHT")
    c.openRecipe = button(c.watchTools, "View recipe", 306, 315, 105, function()
        view.recipeKey, view.recipeKnowledge, view.profession = c.watchRecipeKey, "all", nil
        view.scrollToSelection = true
        setMode("recipes")
    end)
    c.uses = CreateFrame("Frame", nil, c.watchTools)
    c.uses:SetAllPoints()
    label(c.uses, 12, 321, 316, "GameFontNormal"):SetText("Used in recipes")
    c.scanUses = button(c.uses, "Scan uses", 426, 315, 88, function() start(c.useTargets) end)
    c.usesScroll = CreateFrame("ScrollFrame", nil, c.uses, "UIPanelScrollFrameTemplate")
    c.usesScroll:SetPoint("TOPLEFT", 12, -346)
    c.usesScroll:SetSize(480, 98)
    c.usesContent = CreateFrame("Frame", nil, c.usesScroll)
    c.usesContent:SetSize(479, 98)
    c.usesScroll:SetScrollChild(c.usesContent)
    c.emptyUses = label(c.usesContent, 0, 4, 475)
    c.emptyUses:SetText("No known recipes. Import or add a recipe to show more.")
    label(c.watchTools, 12, 451, 502):SetText("Add an item by ID or link")
    c.pin = box(c.watchTools, 17, 469, 243, "", 256, false)
    c.pin:SetScript("OnEnterPressed", pin)
    button(c.watchTools, "Add item", 268, 469, 83, pin)
    c.watchFavoriteAction = button(c.watchTools, "Remove favorite", 375, 469, 139, function()
        if not view.watchID or view.relatedItem then return end
        if view.category == "favorites" or view.category == "removed" then
            toggleFavorite(view.watchID)
        end
    end)

    c.batch = CreateFrame("Frame", nil, right)
    c.batch:SetAllPoints()
    label(c.batch, 12, 256, 39):SetText("Crafts")
    c.crafts = box(c.batch, 55, 250, 49, "1", 3, true)
    label(c.batch, 127, 256, 110):SetText("Lost deposits (c)")
    c.lost = box(c.batch, 237, 250, 90, "0", 9, true)
    c.scanLearned = button(c.batch, "Scan learned", 395, 248, 119, scanLearned)
    c.craftRecipeState = label(c.batch, 335, 251, 179)
    c.craftRecipeState:SetJustifyH("RIGHT")
    c.craftSkill = label(c.batch, 335, 267, 179)
    c.craftSkill:SetJustifyH("RIGHT")
    c.crafts:SetScript("OnTextChanged", refresh)
    c.lost:SetScript("OnTextChanged", refresh)
    c.result = label(c.batch, 12, 281, 502, "GameFontHighlight")
    c.result:SetSpacing(5)
    label(c.batch, 12, 352, 230, "GameFontNormal"):SetText("Reagents from the Auction House")
    local reagentUnitHeading = label(c.batch, 244, 352, 98)
    reagentUnitHeading:SetJustifyH("RIGHT")
    reagentUnitHeading:SetText(muted .. "PRICE EACH" .. reset)
    local reagentCostHeading = label(c.batch, 360, 352, 126)
    reagentCostHeading:SetJustifyH("RIGHT")
    reagentCostHeading:SetText(muted .. "BATCH COST" .. reset)
    c.materialScroll = CreateFrame("ScrollFrame", nil, c.batch, "UIPanelScrollFrameTemplate")
    c.materialScroll:SetPoint("TOPLEFT", 12, -371)
    c.materialScroll:SetSize(476, 61)
    c.materialContent = CreateFrame("Frame", nil, c.materialScroll)
    c.materialContent:SetSize(474, 61)
    c.materialScroll:SetScrollChild(c.materialContent)
    c.materialTitle = label(c.batch, 12, 438, 503)
    c.materialQuote = label(c.batch, 12, 453, 503)
    c.detailNote = label(c.batch, 12, 473, 405)
    local profitHelp = button(c.batch, "Profit help", 425, 468, 89)
    explain(profitHelp, "How profit is calculated", "Revenue = sale price minus the Auction House cut.\n"
        .. "Batch profit = revenue minus ingredient costs and any lost deposits.\n"
        .. "Unit profit = batch profit divided by the number of items made, rounded to the nearest copper.")
    c.status = label(window, 21, 597, WINDOW_WIDTH - 45)
    addPriceLegend(window)
    buildScanQueue(c, header)
    explain(c.watch, "Watchlist", "Look up current Auction House prices and see how they change over time. Scans are saved to each item's chart.")
    explain(c.recipes, "Craft profit", "Estimate what you keep after buying every ingredient from the Auction House and selling the finished batch after fees.")
    explain(c.removedFavorites, "Removed favorites", "Browse items or recipes you unstarred and click Restore favorite to add them back.")
    explain(c.favorites, "Favorites", "Click to show only favorites. Click again to return to your previous list. Watchlist shows favorite items and their price history. Craft Profit shows recipes that make those items, sorted by highest unit profit.")
    explain(c.favoriteButton, "Favorite item", "Add or remove the selected item from your Favorites list. You can also right-click an item or reagent row.")
    explain(c.sort, "Sort", "Requirement uses Herbalism skill or required character level.\n"
        .. "Price is the lowest buyout per item.\n"
        .. "Revenue is what you keep per item after the Auction House cut.\n"
        .. "Batch profit subtracts ingredient costs and lost deposits from batch revenue.\n"
        .. "Unit profit is the average profit per item made.")
    explain(c.priceHelp, "Prices and 24-hour change", "Watchlist arrows compare the latest lowest price with a scan from around 24 hours ago. Price colors show scan age. Profit uses the age of its oldest input price.")
    explain(c.scan, "Scan selected", "In Watchlist, refresh the selected item's price. In Craft Profit, refresh the finished item and enough ingredients for your batch.")
    explain(c.scanList, "Scan list", "Refresh all items matching the current category and search, including items on later pages.")
    explain(c.quickPrices, "Quick prices", "Check lowest buyouts and total listed quantities for the current Watchlist or Favorites. Use a detailed scan for costs by quantity.")
    explain(c.volumeFilter, "Minimum units", "Show items with the chosen quantity available. The average uses the cheapest detailed listings that cover that quantity.")
    explain(c.volumeUnits, "Units to price", "Enter a quantity and press Enter to turn on the filter and price that many units.")
    explain(c.scanRecipeList, "Scan recipe list", "Refresh the finished items and ingredient prices for recipes matching your current profession, learning status, and search, including recipes on later pages.")
    explain(c.scanAll, "Scan all", "Refresh every tracked item, including plants, alchemy, cooking, and items you've added.")
    explain(c.scanUses, "Scan uses", "Refresh the prices of the finished items made with this ingredient.")
    explain(c.import, "Sync recipe status", "Open your own profession window in WoW and click here to update which recipes this character knows. The catalog is already available.")
    explain(c.manual, "Add recipe", "Enter a missing recipe's output, quantity made, and ingredient IDs with amounts.")
    explain(c.notLearned, "Not learned", "Show recipes the game confirmed this character hasn't learned. These recipes are shown in gray.")
    explain(c.uncheckedRecipes, "Unchecked", "Show recipes for which the game hasn't provided a learned status.")
    explain(c.learnedItems, "Learned items", "Show the finished items you can make across all professions. If several learned recipes make the same item, the row uses the recipe with the highest estimated unit profit.")
    explain(c.scanLearned, "Scan learned", "Scan the finished items and ingredients for every learned item recipe across your professions. Shared materials are scanned once for the largest quantity needed by any one recipe.")
    explain(c.profession, "Profession filter", "Choose one profession or see every recipe in the catalog. SKILL shows the required profession rank when known.")
    explain(c.link, "Link to chat", "Put a clickable link to the selected item in your chat input. Press Enter to share it.")
    window:SetScript("OnShow", function()
        c.refreshTimer = C_Timer.NewTicker(30, refresh)
        refresh()
    end)
end

Addon.Refresh = render

local refreshPending = false
local function deferRefresh()
    if refreshPending or not window or not window:IsShown() then return end
    refreshPending = true
    C_Timer.After(Scan.job and 1.6 or 0.1, function()
        refreshPending = false
        refresh()
    end)
end

function Addon.ScanUpdated()
    if not window or not window:IsShown() then return end
    controls.status:SetText(Scan.message)
    if controls.activeJob ~= Scan.job or controls.auctionOpen ~= Scan.open then refresh()
    else deferRefresh() end
end

local function toggle()
    if not window then build() end
    window:SetShown(not window:IsShown())
end

local minimapIcons = {
    { name = "Gold coin", texture = "Interface\\Icons\\INV_Misc_Coin_01" },
    { name = "Coin pouch", texture = "Interface\\Icons\\INV_Misc_Bag_10" },
    { name = "Potion bottle", texture = "Interface\\Icons\\INV_Potion_76" },
}

local function createMinimapButton()
    if not Minimap then return end
    local launcher = CreateFrame("Button", "MarketLedgerMinimapButton", Minimap)
    local angle = tonumber(MarketLedgerDB.minimapAngle) or -math.pi / 4
    local function positionButton()
        local x, y = math.cos(angle), math.sin(angle)
        if GetMinimapShape and GetMinimapShape() == "SQUARE" then
            local edge = math.max(math.abs(x), math.abs(y))
            x, y = x / edge, y / edge
        end
        launcher:ClearAllPoints()
        launcher:SetPoint("CENTER", Minimap, "CENTER", x * Minimap:GetWidth() / 2, y * Minimap:GetHeight() / 2)
    end
    local function followCursor()
        local centerX, centerY = Minimap:GetCenter()
        if not centerX or not centerY then return end
        local x, y = GetCursorPosition()
        local scale = Minimap:GetEffectiveScale()
        local offsetX, offsetY = x / scale - centerX, y / scale - centerY
        if offsetX == 0 and offsetY == 0 then return end
        angle = math.atan2(offsetY, offsetX)
        positionButton()
    end
    launcher:SetSize(31, 31)
    positionButton()
    Minimap:HookScript("OnSizeChanged", positionButton)
    launcher:SetFrameLevel(Minimap:GetFrameLevel() + 8)
    launcher:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    launcher:RegisterForDrag("LeftButton")
    launcher:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local icon = launcher:CreateTexture(nil, "ARTWORK")
    icon:SetSize(20, 20)
    icon:SetPoint("CENTER")
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    icon:SetTexture((minimapIcons[MarketLedgerDB.minimapIcon] or minimapIcons[1]).texture)

    local border = launcher:CreateTexture(nil, "OVERLAY")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

    launcher:SetScript("OnDragStart", function(self)
        GameTooltip:Hide()
        self:SetScript("OnUpdate", followCursor)
    end)
    launcher:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
        followCursor()
        MarketLedgerDB.minimapAngle = angle
    end)
    launcher:SetScript("OnClick", function(self, mouseButton)
        if mouseButton == "LeftButton" then
            toggle()
        elseif mouseButton == "RightButton" then
            GameTooltip:Hide()
            MenuUtil.CreateContextMenu(self, function(_, menu)
                menu:CreateTitle("Market Ledger icon")
                for index, option in ipairs(minimapIcons) do
                    menu:CreateRadio(option.name, function(choice)
                        return (MarketLedgerDB.minimapIcon or 1) == choice
                    end, function(choice)
                        MarketLedgerDB.minimapIcon = choice
                        icon:SetTexture(minimapIcons[choice].texture)
                    end, index)
                end
            end)
        end
    end)
    launcher:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText("Market Ledger")
        GameTooltip:AddLine("Left-click to open. Right-click to choose an icon.", 1, 1, 1, true)
        GameTooltip:AddLine("Drag to move around the minimap.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    launcher:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

local function auctionOpened()
    local ahFrame = AuctionHouseFrame
    if not ahFrame then return end
    if not ahFrame.MarketLedgerButton then
        local open = CreateFrame("Button", nil, ahFrame, "UIPanelButtonTemplate")
        open:SetSize(117, 24)
        open:SetPoint("TOPLEFT", ahFrame, "TOPRIGHT", 3, -9)
        open:SetText("Market Ledger")
        open:SetScript("OnClick", toggle)
        ahFrame.MarketLedgerButton = open
    end
end
Addon.AuctionOpened = auctionOpened

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("ITEM_DATA_LOAD_RESULT")
events:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" and name == addonName then
        MarketLedgerDB = MarketLedgerDB or {}
        for _, field in ipairs({ "markets", "recipes", "syncedRecipes", "pins", "knowledge", "scanQueues",
            "favorites", "favoriteSpells", "removedFavorites", "removedFavoriteSpells" }) do
            MarketLedgerDB[field] = MarketLedgerDB[field] or {}
        end
        for id, hidden in pairs(MarketLedgerDB.hidden or {}) do
            if hidden and not MarketLedgerDB.favorites[id] then MarketLedgerDB.removedFavorites[id] = true end
        end
        MarketLedgerDB.hidden = nil
        MarketLedgerDB.neutral = nil
        MarketLedgerDB.watchUnits = validWatchUnits(MarketLedgerDB.watchUnits) or DEFAULT_WATCH_UNITS
        SLASH_MARKETLEDGER1 = "/marketledger"
        SlashCmdList.MARKETLEDGER = toggle
    elseif event == "PLAYER_LOGIN" then
        createMinimapButton()
    elseif event == "ITEM_DATA_LOAD_RESULT" then
        deferRefresh()
    end
end)
