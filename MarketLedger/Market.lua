local _, Addon = ...
local Market = {}
Addon.Market = Market
Market.FRESH_SECONDS = 900
Market.HISTORY_DAYS = 90
Market.FACTION_CUT = 5
local DAY_SECONDS = 86400
local HOUR_SECONDS = 3600

function Market.SaleFee(gross, cut)
    return math.ceil(gross * cut / 100)
end

function Market.GetMarketKey()
    local guid = UnitGUID("player") or ""
    local server = guid:match("^Player%-(%d+)%-") or GetRealmName()
    if not server or server == "" then return end
    return table.concat({
        GetCurrentRegion(), server,
        UnitFactionGroup("player") or "Unknown",
    }, ":")
end

function Market.GetBook()
    local key = Market.GetMarketKey()
    if not key then return end
    local book = MarketLedgerDB.markets[key]
    if not book then
        book = {}
        MarketLedgerDB.markets[key] = book
    end
    return book
end

function Market.PriceQuote(item)
    if not item then return end
    local detail, quick = item.quote, item.quick
    if quick and (not detail or quick.at > detail.at) then return quick end
    return detail
end

function Market.LastScanAt(book)
    local latest
    for _, item in pairs(book) do
        local quote = Market.PriceQuote(item)
        local timestamp = quote and quote.at
        if timestamp and (not latest or timestamp > latest) then latest = timestamp end
    end
    return latest
end

function Market.Snapshot(tiers, complete, commodity, now)
    local levels, quantity = {}, 0
    for price, units in pairs(tiers) do
        levels[#levels + 1] = { price, units }
        quantity = quantity + units
    end
    table.sort(levels, function(a, b) return a[1] < b[1] end)
    return {
        at = now, levels = levels, units = quantity,
        price = levels[1] and levels[1][1],
        complete = complete, commodity = commodity,
    }
end

local function saveRecentPrice(item, quote, oldestHour)
    if not quote or not quote.price then return end
    local hour = math.floor(quote.at / HOUR_SECONDS)
    if hour < oldestHour then return end
    item.recentPrices = item.recentPrices or {}
    local previous = item.recentPrices[hour]
    if not previous or previous.at < quote.at then
        item.recentPrices[hour] = { at = quote.at, price = quote.price }
    end
end

function Market.Store(book, itemID, quote)
    local item = book[itemID] or { history = {} }
    book[itemID] = item
    local previous
    if quote.quick then
        previous, item.quick = item.quick, quote
    else
        previous, item.quote = item.quote, quote
    end
    local oldestHour = math.floor((Market.PriceQuote(item).at - 2 * DAY_SECONDS) / HOUR_SECONDS)
    saveRecentPrice(item, previous, oldestHour)
    saveRecentPrice(item, quote, oldestHour)
    for hour in pairs(item.recentPrices or {}) do
        if hour < oldestHour then item.recentPrices[hour] = nil end
    end
    local day = math.floor(quote.at / DAY_SECONDS)
    if quote.price then item.history[day] = quote.price end
    for savedDay in pairs(item.history) do
        if savedDay <= day - Market.HISTORY_DAYS then item.history[savedDay] = nil end
    end
end

function Market.PriceDayBaseline(item, quote, now)
    local cutoff = now - DAY_SECONDS
    if not item or not quote or not quote.price or quote.at <= cutoff then return end
    local baseline
    local function consider(sample)
        if sample and sample.price and sample.at <= cutoff and sample.at >= cutoff - DAY_SECONDS
            and (not baseline or sample.at > baseline.at) then
            baseline = sample
        end
    end
    consider(item.quote)
    consider(item.quick)
    for _, sample in pairs(item.recentPrices or {}) do consider(sample) end
    return baseline
end

function Market.GetHistory(item, days, now)
    local points = {}
    local today = math.floor(now / DAY_SECONDS)
    for day = today - days + 1, today do
        local price = item and item.history[day]
        if price then points[#points + 1] = { day = day, price = price } end
    end
    return points, today
end

function Market.BuyCost(quote, quantity)
    if not quote then return nil, "scan needed" end
    local remaining, cost = quantity, 0
    for _, level in ipairs(quote.levels) do
        local units = math.min(level[2], remaining)
        cost = cost + level[1] * units
        remaining = remaining - units
        if remaining == 0 then return cost end
    end
    if quote.complete then return nil, "only " .. quote.units .. " available" end
    return nil, "need more listing depth"
end

function Market.Estimate(book, recipe, crafts, cut, lostDeposit)
    local output = book[recipe.output] and book[recipe.output].quote
    local result = { lines = {}, quantity = recipe.yield * crafts }
    local costs, missing, oldestCost = 0, false, nil
    for _, reagent in ipairs(recipe.reagents) do
        local quote = book[reagent.id] and book[reagent.id].quote
        local quantity = reagent.count * crafts
        local cost, reason = Market.BuyCost(quote, quantity)
        result.lines[#result.lines + 1] = {
            id = reagent.id, quantity = quantity, cost = cost, reason = reason,
        }
        costs = costs + (cost or 0)
        missing = missing or not cost
        if cost then oldestCost = math.min(oldestCost or quote.at, quote.at) end
    end
    if not missing then
        result.cost = costs
        result.costAt = oldestCost
        result.breakEven = math.ceil((costs + lostDeposit) * 100 / ((100 - cut) * result.quantity))
    end
    if not recipe.output then
        result.note = "This recipe has no separate Auction House output. Reagent prices still apply."
        result.breakEven = nil
    elseif not output then
        result.note = "Scan the recipe to get a sale price."
    elseif not output.price then
        result.note = "No finished-item buyout found."
    else
        result.unitPrice = output.price
        result.gross = output.price * result.quantity
        result.fee = Market.SaleFee(result.gross, cut)
        result.net = result.gross - result.fee
        if result.cost then
            result.profit = result.net - result.cost - lostDeposit
            result.unitProfit = result.profit / result.quantity
            result.profitAt = math.min(output.at, oldestCost or output.at)
        end
    end
    if missing and not result.note then result.note = "See the reagent list for missing prices or quantities." end
    return result
end
