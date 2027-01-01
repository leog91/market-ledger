local _, Addon = ...

Addon.Herbs = {
    [2447] = "Peacebloom", [765] = "Silverleaf", [2449] = "Earthroot",
    [785] = "Mageroyal", [2450] = "Briarthorn", [2452] = "Swiftthistle",
    [3820] = "Stranglekelp", [2453] = "Bruiseweed", [3355] = "Wild Steelbloom",
    [3369] = "Grave Moss", [3356] = "Kingsblood", [3357] = "Liferoot",
    [3818] = "Fadeleaf", [3821] = "Goldthorn", [3358] = "Khadgar's Whisker",
    [3819] = "Wintersbite", [4625] = "Firebloom", [8831] = "Purple Lotus",
    [8836] = "Arthas' Tears", [8838] = "Sungrass", [8839] = "Blindweed",
    [8845] = "Ghost Mushroom", [8846] = "Gromsblood", [13464] = "Golden Sansam",
    [13463] = "Dreamfoil", [13465] = "Mountain Silversage", [13466] = "Plaguebloom",
    [13467] = "Icecap", [13468] = "Black Lotus", [248821] = "Demonsage",
    [248822] = "Death Lotus", [248823] = "Marefoil",
}

Addon.HerbSkills = {
    [2447] = 1, [765] = 1, [2449] = 15, [785] = 50, [2450] = 70,
    [3820] = 85, [2453] = 100, [3355] = 115, [3369] = 120, [3356] = 125,
    [3357] = 150, [3818] = 160, [3821] = 170, [3358] = 185, [3819] = 195,
    [4625] = 205, [8831] = 210, [8836] = 220, [8838] = 230, [8839] = 235,
    [8845] = 245, [8846] = 250, [13464] = 260, [13463] = 270, [13465] = 280,
    [13466] = 285, [13467] = 290, [13468] = 300, [248821] = 300, [248823] = 300,
}

Addon.HerbSources = {
    [2447] = "Elwynn Forest, Dun Morogh, Teldrassil",
    [765] = "Elwynn Forest, Dun Morogh, Teldrassil",
    [2449] = "Elwynn Forest, Dun Morogh, Westfall",
    [785] = "Westfall, Loch Modan, Silverpine Forest",
    [2450] = "Westfall, Duskwood, Silverpine Forest",
    [2452] = "Bonus drop from Mageroyal and Briarthorn nodes.",
    [3820] = "Shallow water in Wetlands, Westfall, and Ashenvale",
    [2453] = "Westfall, Duskwood, Redridge Mountains",
    [3355] = "Hills in Arathi Highlands, Stranglethorn Vale, and Wetlands",
    [3369] = "Graveyards in Duskwood and Desolace",
    [3356] = "Wetlands, Hillsbrad Foothills, Stranglethorn Vale",
    [3357] = "Near water in Wetlands, Hillsbrad Foothills, and Stranglethorn Vale",
    [3818] = "Stranglethorn Vale, Arathi Highlands, Dustwallow Marsh",
    [3821] = "Cliffs in Arathi Highlands, Stranglethorn Vale, and The Hinterlands",
    [3358] = "Near trees in Stranglethorn Vale, Feralas, and Arathi Highlands",
    [3819] = "Open terrain in Alterac Mountains",
    [4625] = "Tanaris, Searing Gorge, Blasted Lands",
    [8831] = "Near ruins in Azshara, Feralas, and Tanaris",
    [8836] = "Eastern Plaguelands, Western Plaguelands, Felwood",
    [8838] = "Feralas, Azshara, The Hinterlands",
    [8839] = "Near water in Swamp of Sorrows and Un'Goro Crater",
    [8845] = "Caves in The Hinterlands",
    [8846] = "Felwood, Blasted Lands, Desolace",
    [13464] = "Azshara, Un'Goro Crater, Eastern Plaguelands",
    [13463] = "Azshara, Eastern Plaguelands, Un'Goro Crater",
    [13465] = "High ground in Winterspring, Eastern Plaguelands, and Azshara",
    [13466] = "Eastern Plaguelands, Western Plaguelands, Felwood",
    [13467] = "Hills and cliffs in Winterspring",
    [13468] = "Burning Steppes, Silithus, Winterspring, Eastern Plaguelands",
    [248821] = "Rare Mountain Silversage nodes in Mount Hyjal",
    [248822] = "Rare bonus from Mount Hyjal herbs, including Marefoil and Demonsage.",
    [248823] = "Rare Dreamfoil nodes in Mount Hyjal",
}

Addon.Fish = {
    [6522] = "Deviate Fish", [21071] = "Raw Sagefish", [21153] = "Raw Greater Sagefish",
    [13755] = "Raw Winter Squid", [13759] = "Raw Nightfin Snapper", [13758] = "Raw Redgill",
    [13760] = "Raw Sunscale Salmon", [13754] = "Raw Glossy Mightfish", [4603] = "Raw Spotted Yellowtail",
    [6362] = "Raw Rockscale Cod", [13889] = "Raw Whitescale Salmon", [13888] = "Darkclaw Lobster",
    [13422] = "Stonescale Eel", [6359] = "Firefin Snapper", [6358] = "Oily Blackmouth",
    [13546] = "Bloodbelly Fish", [12238] = "Darkshore Grouper", [13893] = "Large Raw Mightfish",
    [13757] = "Lightning Eel", [6291] = "Raw Brilliant Smallfish", [6308] = "Raw Bristle Whisker Catfish",
    [6317] = "Raw Loch Frenzy", [6289] = "Raw Longjaw Mud Snapper", [8365] = "Raw Mithril Head Trout",
    [6361] = "Raw Rainbow Fin Albacore", [6303] = "Raw Slitherskin Mackerel",
    [8959] = "Raw Spinefin Halibut", [13756] = "Raw Summer Bass", [6299] = "Sickly Looking Fish",
    [13890] = "Plated Armorfish", [251524] = "Whimsyfin",
}

-- Trophy fish, uncommon fish, and other direct catches. Cooking keeps its own fish list.
Addon.FishingExtras = {
    [6292] = "10 Pound Mud Snapper", [6294] = "12 Pound Mud Snapper", [6295] = "15 Pound Mud Snapper",
    [6309] = "17 Pound Catfish", [6310] = "19 Pound Catfish", [6311] = "22 Pound Catfish",
    [6363] = "26 Pound Catfish", [6364] = "32 Pound Catfish",
    [13876] = "40 Pound Yellowtail", [13877] = "47 Pound Yellowtail", [13878] = "53 Pound Yellowtail",
    [13879] = "59 Pound Yellowtail", [13880] = "68 Pound Yellowtail",
    [13882] = "42 Pound Redgill", [13883] = "45 Pound Redgill", [13884] = "49 Pound Redgill",
    [13885] = "34 Pound Redgill", [13886] = "37 Pound Redgill", [13887] = "52 Pound Redgill",
    [13901] = "15 Pound Salmon", [13902] = "18 Pound Salmon", [13903] = "22 Pound Salmon",
    [13904] = "25 Pound Salmon", [13905] = "29 Pound Salmon", [13906] = "32 Pound Salmon",
    [13907] = "7 Pound Lobster", [13908] = "9 Pound Lobster", [13909] = "12 Pound Lobster",
    [13910] = "15 Pound Lobster", [13911] = "19 Pound Lobster", [13912] = "21 Pound Lobster",
    [13913] = "22 Pound Lobster", [13914] = "70 Pound Mightfish", [13915] = "85 Pound Mightfish",
    [13916] = "92 Pound Mightfish", [13917] = "103 Pound Mightfish",
    [6360] = "Steelscale Crushfish", [19808] = "Rockhide Strongfish",
    [6643] = "Bloated Brilliant Smallfish", [6644] = "Bloated Mackerel", [6645] = "Bloated Mud Snapper",
    [6647] = "Bloated Bristle Whisker Catfish", [8366] = "Bloated Mithril Head Trout",
    [13881] = "Bloated Redgill", [13891] = "Bloated Whitescale Salmon",
    [21162] = "Bloated Oily Blackmouth", [21163] = "Bloated Firefin Snapper",
    [21164] = "Bloated Rockscale Cod", [21243] = "Bloated Glossy Mightfish",
    [6458] = "Oil Covered Fish", [7973] = "Big-mouth Clam", [7070] = "Elemental Water", [7079] = "Globe of Water",
    [7080] = "Essence of Water", [3820] = "Stranglekelp", [8350] = "The 1 Ring",
    [6351] = "Dented Crate", [6352] = "Waterlogged Crate", [6357] = "Sealed Crate", [13874] = "Heavy Crate",
    [20708] = "Tightly Sealed Trunk", [21113] = "Watertight Trunk", [21150] = "Iron Bound Trunk",
    [21228] = "Mithril Bound Trunk", [6356] = "Battered Chest", [20709] = "Rumsey Rum Light",
}

Addon.BoundFishingCatches = {
    [6643] = true, [6645] = true, [6647] = true, [8366] = true, [13881] = true, [13891] = true,
    [21162] = true, [21163] = true, [21164] = true, [21243] = true,
}

Addon.CookingIngredients = {
    [2678] = "Mild Spices", [2692] = "Hot Spices", [3713] = "Soothing Spices",
    [159] = "Refreshing Spring Water", [1468] = "Murloc Fin", [12037] = "Mystery Meat",
}

Addon.TransmuteItems = {
    [12360] = "Arcanite Bar", [12359] = "Thorium Bar", [12363] = "Arcane Crystal",
    [3575] = "Iron Bar", [3577] = "Gold Bar", [3860] = "Mithril Bar", [6037] = "Truesilver Bar",
    [7076] = "Essence of Earth", [7078] = "Essence of Fire", [7080] = "Essence of Water",
    [7082] = "Essence of Air", [12803] = "Living Essence", [12808] = "Essence of Undeath",
}

Addon.Consumables = {
    [2455] = "Minor Mana Potion", [3385] = "Lesser Mana Potion", [3827] = "Mana Potion",
    [6149] = "Greater Mana Potion", [13443] = "Superior Mana Potion", [13444] = "Major Mana Potion",
    [3928] = "Superior Healing Potion", [13446] = "Major Healing Potion",
    [18253] = "Major Rejuvenation Potion", [241650] = "Major Discolored Healing Potion",
    [2459] = "Swiftness Potion", [5634] = "Free Action Potion", [20008] = "Living Action Potion",
    [9172] = "Invisibility Potion", [3387] = "Limited Invulnerability Potion",
    [13442] = "Mighty Rage Potion", [13455] = "Greater Stoneshield Potion",
    [13456] = "Greater Frost Protection Potion", [13457] = "Greater Fire Protection Potion",
    [13458] = "Greater Nature Protection Potion", [13459] = "Greater Shadow Protection Potion",
    [13460] = "Greater Holy Protection Potion", [13461] = "Greater Arcane Protection Potion",
    [250937] = "Major Spellblasting Potion", [250943] = "Major Frenzy Potion",
    [5997] = "Elixir of Minor Defense", [13445] = "Elixir of Greater Defense",
    [13452] = "Elixir of the Mongoose", [13453] = "Elixir of Brute Force",
    [13454] = "Greater Arcane Elixir", [9264] = "Elixir of Shadow Power",
    [17708] = "Elixir of Frost Power", [21546] = "Elixir of Holy Power",
    [250343] = "Elixir of Nature Power", [250341] = "Greater Mageblood Elixir",
    [250333] = "Greater Cleric's Elixir", [246948] = "Distilled Firewater",
    [250329] = "Elixir of the Phalanx", [250350] = "Elixir of Ferocity",
    [250347] = "Elixir of Greater Spirit", [250949] = "Major Mender's Potion",
    [13506] = "Flask of Petrification", [13510] = "Flask of the Titans",
    [13511] = "Flask of Distilled Wisdom", [13512] = "Flask of Supreme Power",
    [13513] = "Flask of Chromatic Resistance", [274273] = "Flask of Natural Accuracy",
    [274274] = "Flask of Natural Aggression", [274275] = "Flask of Natural Precision",
    [274276] = "Flask of Natural Swiftness",
}

local knownRecipeHerbs = {
    [2459] = { 2450, 2452 }, [9172] = { 8838, 8845 },
    [13442] = { 8846 }, [13443] = { 8838, 8839 }, [13444] = { 13463, 13467 },
    [13452] = { 13465, 13466 }, [13453] = { 8846, 13466 }, [13454] = { 13463, 13465 },
    [13457] = { 13463 }, [13459] = { 13463 }, [9264] = { 8845 },
    [18253] = { 13463, 13464 }, [246948] = { 3819, 8846 },
    [250333] = { 8831, 8836 }, [250329] = { 8838, 13464 }, [250350] = { 8845, 8846 },
    [250341] = { 8836, 8839 }, [250343] = { 8838, 13464 }, [250347] = { 8831, 8836 },
    [250937] = { 13463, 13465 }, [250943] = { 8839, 13466 }, [250949] = { 8838, 13463 },
}

local function recipe(output, name, materials, group)
    return { output = output, name = name, yield = 1, reagents = materials, group = group }
end

local function flask(output, first, firstCount, second, secondCount, lotus, vial)
    return recipe(output, Addon.Consumables[output], {
        { id = first, count = firstCount }, { id = second, count = secondCount },
        { id = lotus, count = 1 }, { id = vial, count = 1 },
    }, "flasks")
end

Addon.StarterRecipes = {
    [5997] = recipe(5997, "Elixir of Minor Defense", {
        { id = 765, count = 1 }, { id = 2447, count = 1 }, { id = 3371, count = 1 },
    }),
    [6149] = recipe(6149, "Greater Mana Potion", {
        { id = 3358, count = 1 }, { id = 3821, count = 1 }, { id = 3372, count = 1 },
    }),
    [13506] = flask(13506, 13423, 30, 13465, 10, 13468, 8925),
    [13510] = flask(13510, 8846, 20, 13423, 6, 13468, 8925),
    [13511] = flask(13511, 13463, 20, 13467, 6, 13468, 8925),
    [13512] = flask(13512, 13463, 20, 13465, 6, 13468, 8925),
    [13513] = flask(13513, 13467, 20, 13465, 6, 13468, 8925),
    [274273] = flask(274273, 248821, 12, 13464, 9, 248822, 18256),
    [274274] = flask(274274, 248821, 18, 13465, 6, 248822, 18256),
    [274275] = flask(274275, 248823, 12, 13463, 9, 248822, 18256),
    [274276] = flask(274276, 248823, 18, 13467, 6, 248822, 18256),
    [12360] = recipe(12360, "Arcanite Bar", { { id = 12359, count = 1 }, { id = 12363, count = 1 } }, "transmutes"),
    [3577] = recipe(3577, "Gold Bar", { { id = 3575, count = 1 } }, "transmutes"),
    [6037] = recipe(6037, "Truesilver Bar", { { id = 3860, count = 1 } }, "transmutes"),
    [7076] = recipe(7076, "Essence of Earth", { { id = 7078, count = 1 } }, "transmutes"),
    [7078] = recipe(7078, "Essence of Fire", { { id = 7082, count = 1 } }, "transmutes"),
    [7080] = recipe(7080, "Essence of Water", { { id = 7076, count = 1 } }, "transmutes"),
    [7082] = recipe(7082, "Essence of Air", { { id = 7080, count = 1 } }, "transmutes"),
    [12803] = recipe(12803, "Living Essence", { { id = 7076, count = 1 } }, "transmutes"),
    [12808] = recipe(12808, "Essence of Undeath", { { id = 7080, count = 1 } }, "transmutes"),
    [6657] = recipe(6657, "Savory Deviate Delight", { { id = 6522, count = 1 }, { id = 2678, count = 1 } }, "meals"),
    [21072] = recipe(21072, "Smoked Sagefish", { { id = 21071, count = 1 }, { id = 2678, count = 1 } }, "meals"),
    [21217] = recipe(21217, "Sagefish Delight", { { id = 21153, count = 1 }, { id = 2692, count = 1 } }, "meals"),
    [13928] = recipe(13928, "Grilled Squid", { { id = 13755, count = 1 }, { id = 3713, count = 1 } }, "meals"),
    [13931] = recipe(13931, "Nightfin Soup", { { id = 13759, count = 1 }, { id = 159, count = 1 } }, "meals"),
    [4594] = recipe(4594, "Rockscale Cod", { { id = 6362, count = 1 } }, "meals"),
}

local starterSpellIDs = {
    [5997] = 7183, [6149] = 11448,
    [13506] = 17634, [13510] = 17635, [13511] = 17636, [13512] = 17637, [13513] = 17638,
    [274273] = 1293559, [274274] = 1293560, [274275] = 1293561, [274276] = 1293562,
    [6657] = 8238, [21072] = 25704, [21217] = 25954,
    [13928] = 18240, [13931] = 18243, [4594] = 7828,
}
for id, spellID in pairs(starterSpellIDs) do
    local starter = Addon.StarterRecipes[id]
    starter.spellID = spellID
    starter.profession = starter.group == "meals" and 185 or 171
end

Addon.Professions = {
    [40] = "Poisons", [129] = "First Aid", [164] = "Blacksmithing", [165] = "Leatherworking",
    [171] = "Alchemy", [182] = "Herbalism", [185] = "Cooking", [186] = "Mining", [197] = "Tailoring",
    [202] = "Engineering", [333] = "Enchanting", [356] = "Fishing", [393] = "Skinning",
}

local recipeCache
local usesCache = {}

function Addon.Recipes()
    if recipeCache then return recipeCache end
    local records = {}
    for key, record in pairs(Addon.RecipeCatalog) do records[key] = record end
    for id, record in pairs(Addon.StarterRecipes) do
        local key = record.spellID or ("starter:" .. id)
        if not records[key] then
            local represented = false
            for _, existing in pairs(records) do
                if existing.output == id then represented = true; break end
            end
            if not represented then records[key] = record end
        end
    end
    for id, record in pairs(MarketLedgerDB.recipes) do
        local key = record.spellID or ("item:" .. id)
        if not records[key] or not record.spellID then records[key] = record end
    end
    for key, record in pairs(MarketLedgerDB.syncedRecipes) do records[key] = record end
    recipeCache = records
    return records
end

function Addon.RecipeForItem(itemID)
    if not itemID then return end
    local match, matchKey, matchLearned
    for key, record in pairs(Addon.Recipes()) do
        if record.output == itemID then
            if key == "item:" .. itemID then return record, key end
            local learned = Addon.RecipeKnowledge(record) == true
            if not match or learned and not matchLearned
                or learned == matchLearned and tostring(key) < tostring(matchKey) then
                match, matchKey, matchLearned = record, key, learned
            end
        end
    end
    return match, matchKey
end

local fallbackNames = {
    [3371] = "Empty Vial", [3372] = "Leaded Vial", [8925] = "Crystal Vial",
    [13423] = "Stonescale Oil", [18256] = "Imbued Vial",
}
local requested = {}

function Addon.ItemName(id)
    local name = C_Item.GetItemNameByID(id)
    if name then return name end
    if not requested[id] then
        requested[id] = true
        C_Item.RequestLoadItemDataByID(id)
    end
    local starter = Addon.StarterRecipes[id]
    return Addon.Herbs[id] or Addon.Consumables[id] or Addon.Fish[id] or Addon.FishingExtras[id] or Addon.CookingIngredients[id]
        or Addon.TransmuteItems[id] or (starter and starter.name) or fallbackNames[id] or ("Item #" .. id)
end

function Addon.ItemIcon(id)
    return C_Item.GetItemIconByID(id) or "Interface\\Icons\\INV_Misc_QuestionMark"
end

function Addon.AlchemyGroup(id, recipe)
    recipe = recipe or MarketLedgerDB.recipes[id] or Addon.StarterRecipes[id]
    if recipe and recipe.group == "meals" or Addon.Fish[id] or Addon.CookingIngredients[id] then return end
    if Addon.TransmuteItems[id] or recipe and (recipe.group == "transmutes" or (recipe.name or ""):find("^Transmute:")) then
        return "transmutes"
    end
    if not Addon.Consumables[id] and not recipe and not MarketLedgerDB.pins[id] then return end
    local _, _, _, _, _, classID, subclassID = C_Item.GetItemInfoInstant(id)
    local kinds = Enum.ItemConsumableSubclass
    if classID == Enum.ItemClass.Consumable and kinds then
        if subclassID == kinds.Potion then return "potions" end
        if subclassID == kinds.Elixir then return "elixirs" end
        if subclassID == kinds.Flasksphials then return "flasks" end
    end
    local name = Addon.Consumables[id] or (recipe and recipe.name)
    if name then
        if name:find("Potion", 1, true) then return "potions" end
        if name:find("Elixir", 1, true) then return "elixirs" end
        if name:find("Flask", 1, true) then return "flasks" end
    elseif not recipe and classID ~= Enum.ItemClass.Consumable then
        return
    end
    return "other"
end

function Addon.CookingGroup(id)
    if Addon.Fish[id] then return "fish" end
    if Addon.CookingIngredients[id] then return "ingredients" end
    local recipe = MarketLedgerDB.recipes[id] or Addon.StarterRecipes[id]
    if recipe and recipe.group == "meals" then return "meals" end
end

function Addon.RecipeUses(herbID)
    if usesCache[herbID] then return usesCache[herbID] end
    local outputs = {}
    for output, herbs in pairs(knownRecipeHerbs) do
        for _, id in ipairs(herbs) do
            if id == herbID then outputs[output] = 1 end
        end
    end
    local overrides = {}
    for _, record in pairs(Addon.Recipes()) do
        local output = record.output
        if output then
            if overrides[output] == nil then overrides[output] = false end
            for _, reagent in ipairs(record.reagents) do
                if reagent.id == herbID then overrides[output] = true end
            end
        end
    end
    for output, used in pairs(overrides) do outputs[output] = used and 1 or nil end
    usesCache[herbID] = outputs
    return outputs
end

function Addon.RequiredLevel(id)
    local _, _, _, _, level = C_Item.GetItemInfo(id)
    return level
end

local function characterKnowledge()
    local guid = UnitGUID("player")
    if not guid then return end
    if not MarketLedgerDB.knowledge[guid] then MarketLedgerDB.knowledge[guid] = {} end
    return MarketLedgerDB.knowledge[guid]
end

function Addon.RecipeKnowledge(record)
    if not record then return end
    local spellID = record.spellID or starterSpellIDs[record.output]
    if not spellID then return end
    local knowledge = characterKnowledge()
    if IsPlayerSpell and IsPlayerSpell(spellID) then return true end
    if knowledge then return knowledge[spellID] end
end

function Addon.SaveManualRecipe(output, yield, ingredients, group)
    if not output or output < 1 or output > 2147483647 or not yield or yield < 1 then
        return nil, "Enter a valid output item and yield."
    end
    local totals, reagents = {}, {}
    for token in ingredients:gmatch("[^,]+") do
        local textID, textCount = token:match("^%s*(%d+)%s*:%s*(%d+)%s*$")
        local id, count = tonumber(textID), tonumber(textCount)
        if not id or id < 1 or id > 2147483647 or id == output or count < 1 or count > 999 then
            return nil, "Use ingredient ID:quantity, separated by commas."
        end
        if not totals[id] then
            totals[id] = { id = id, count = 0 }
            reagents[#reagents + 1] = totals[id]
        end
        totals[id].count = totals[id].count + count
    end
    if #reagents == 0 then return nil, "Enter at least one ingredient." end
    local record = recipe(output, Addon.ItemName(output), reagents, group)
    record.yield = yield
    record.profession = group == "meals" and 185 or 171
    MarketLedgerDB.recipes[output] = record
    recipeCache, usesCache = nil, {}
    return record
end

function Addon.ReadRecipe(api, spellID, basicType, automaticType)
    local info = api.GetRecipeInfo(spellID)
    if not info or not info.learned then return end
    local schematic = api.GetRecipeSchematic(spellID, false)
    if not schematic or not schematic.outputItemID or not schematic.quantityMin or schematic.quantityMin < 1 then
        return nil, true
    end
    local recipe = {
        output = schematic.outputItemID, name = info.name, yield = schematic.quantityMin,
        reagents = {}, spellID = spellID,
    }
    local materials = {}
    for _, slot in ipairs(schematic.reagentSlotSchematics or {}) do
        if slot.reagentType == basicType and slot.required ~= false then
            local options = slot.reagents
            local item = options and #options == 1 and options[1]
            if not item or not item.itemID or (slot.quantityRequired or 0) <= 0 then return nil, true end
            if not materials[item.itemID] then
                materials[item.itemID] = { id = item.itemID, count = 0 }
                recipe.reagents[#recipe.reagents + 1] = materials[item.itemID]
            end
            materials[item.itemID].count = materials[item.itemID].count + slot.quantityRequired
        elseif slot.reagentType ~= automaticType and slot.required then
            return nil, true
        end
    end
    if #recipe.reagents == 0 then return nil, true end
    return recipe
end

function Addon.SyncRecipes()
    local api = C_TradeSkillUI
    if not api or not api.GetFilteredRecipeIDs then return nil, "The profession API is unavailable." end
    if not ProfessionsFrame or not ProfessionsFrame:IsShown() then
        return nil, "Open your profession window in WoW, then click Sync recipe status."
    end
    if api.IsDataSourceChanging and api.IsDataSourceChanging() then
        return nil, "Profession data is loading. Try again in a moment."
    end
    if (api.IsTradeSkillLinked and api.IsTradeSkillLinked()) or (api.IsTradeSkillGuild and api.IsTradeSkillGuild())
        or (api.IsNPCCrafting and api.IsNPCCrafting()) then
        return nil, "Open your own profession window to sync recipes."
    end
    local profession = api.GetBaseProfessionInfo()
    local skill = profession and profession.professionID
    if not Addon.Professions[skill] then return nil, "Open a profession with recipes to sync." end

    local kinds = Enum.CraftingReagentType
    local knowledge = characterKnowledge()
    if not knowledge then return nil, "Your character data is still loading." end
    local ids = {}
    for _, record in pairs(Addon.Recipes()) do
        if record.spellID and record.profession == skill then ids[record.spellID] = true end
    end
    for _, spellID in ipairs(api.GetFilteredRecipeIDs() or {}) do ids[spellID] = true end
    local summary = { profession = skill, learned = 0, missing = 0, unchecked = 0 }
    for spellID in pairs(ids) do
        local info = api.GetRecipeInfo(spellID)
        if info and type(info.learned) == "boolean" then knowledge[spellID] = info.learned end
        local learned = knowledge[spellID] == true or (IsPlayerSpell and IsPlayerSpell(spellID))
        if learned then
            knowledge[spellID] = true
            summary.learned = summary.learned + 1
            if info and info.learned then
                local record = Addon.ReadRecipe(api, spellID, kinds.Basic, kinds.Automatic)
                if record then
                    local known = Addon.RecipeCatalog[spellID]
                    local starter = Addon.StarterRecipes[record.output]
                    record.group = skill == 185 and "meals" or (starter and starter.group)
                    record.profession = skill
                    record.skill = known and known.skill
                    MarketLedgerDB.syncedRecipes[spellID] = record
                end
            end
        elseif knowledge[spellID] == false then
            summary.missing = summary.missing + 1
        else
            summary.unchecked = summary.unchecked + 1
        end
    end
    recipeCache, usesCache = nil, {}
    return summary
end
