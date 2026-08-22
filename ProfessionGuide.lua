--[[
    Profession Guide v1.0 - Interactive Profession Leveling Guide
    Vanilla WoW 1.12
    
    Supports: Tailoring, Blacksmithing, Leatherworking, Alchemy, Engineering,
              Enchanting, Cooking, First Aid
]]

local PG = CreateFrame("Frame", "ProfessionGuideFrame", UIParent)

-- Extended API detection (ClassicAPI.dll backports modern API into 1.12.1;
-- auto-detects and falls back to stock 1.12 API when absent)
local HAS_CLASSIC_API = type(C_Timer) == "table" and type(C_SpellBook) == "table"

-- SkillLine.dbc ids for direct rank lookup via C_SpellBook.GetSkillLineRank
PG.skillIDs = {
    ["Blacksmithing"]   = 164,
    ["Leatherworking"]  = 165,
    ["Alchemy"]         = 171,
    ["Cooking"]         = 185,
    ["Tailoring"]       = 197,
    ["Engineering"]     = 202,
    ["Enchanting"]      = 333,
    ["First Aid"]       = 129,
}

-- Profession data database
PG.guides = {
    -- TAILORING
    ["Tailoring"] = {
        {skill = 1,   item = "Bolt of Linen Cloth",            spell = "Bolt of Linen Cloth",           materials = "2 Linen Cloth",                     notes = "Make until 45, then only if needed"},
        {skill = 40,  item = "Linen Belt",                     spell = "Linen Belt",                    materials = "1 Bolt of Linen Cloth, 1 Coarse Thread"},
        {skill = 70,  item = "Reinforced Linen Cape",          spell = "Reinforced Linen Cape",         materials = "2 Bolt of Linen Cloth, 3 Coarse Thread"},
        {skill = 75,  item = "Bolt of Woolen Cloth",           spell = "Bolt of Woolen Cloth",          materials = "3 Wool Cloth"},
        {skill = 100, item = "Simple Kilt",                    spell = "Simple Kilt",                   materials = "4 Bolt of Linen Cloth, 1 Fine Thread"},
        {skill = 110, item = "Double-stitched Woolen Shoulders", spell = "Double-stitched Woolen Shoulders", materials = "3 Bolt of Woolen Cloth, 2 Fine Thread"},
        {skill = 125, item = "Bolt of Silk Cloth",             spell = "Bolt of Silk Cloth",            materials = "4 Silk Cloth",                    notes = "Make ~201 bolts"},
        {skill = 145, item = "Azure Silk Hood",                spell = "Azure Silk Hood",               materials = "2 Bolt of Silk Cloth, 2 Blue Dye, 1 Fine Thread"},
        {skill = 160, item = "Silk Headband",                  spell = "Silk Headband",                 materials = "3 Bolt of Silk Cloth, 2 Fine Thread"},
        {skill = 170, item = "Formal White Shirt",             spell = "Formal White Shirt",            materials = "3 Bolt of Silk Cloth, 2 Bleach, 1 Fine Thread"},
        {skill = 175, item = "Bolt of Mageweave",              spell = "Bolt of Mageweave",             materials = "5 Mageweave Cloth",               notes = "Make ~94 bolts"},
        {skill = 185, item = "Crimson Silk Vest",              spell = "Crimson Silk Vest",             materials = "4 Bolt of Silk Cloth, 2 Fine Thread, 2 Red Dye"},
        {skill = 205, item = "Crimson Silk Pantaloons",        spell = "Crimson Silk Pantaloons",       materials = "4 Bolt of Silk Cloth, 2 Red Dye, 2 Silken Thread"},
        {skill = 215, item = "Orange Mageweave Shirt",       spell = "Orange Mageweave Shirt",        materials = "1 Bolt of Mageweave, 1 Orange Dye, 1 Heavy Silken Thread"},
        {skill = 220, item = "Black Mageweave Gloves",         spell = "Black Mageweave Gloves",        materials = "2 Bolt of Mageweave, 2 Heavy Silken Thread"},
        {skill = 230, item = "Black Mageweave Headband",       spell = "Black Mageweave Headband",      materials = "3 Bolt of Mageweave, 2 Heavy Silken Thread"},
        {skill = 250, item = "Bolt of Runecloth",              spell = "Bolt of Runecloth",             materials = "5 Runecloth",                     notes = "Make ~239 bolts"},
        {skill = 260, item = "Runecloth Belt",                 spell = "Runecloth Belt",                materials = "3 Bolt of Runecloth, 1 Rune Thread", notes = "Or make Runecloth Bag (AH)"},
        {skill = 280, item = "Runecloth Bag",                  spell = "Runecloth Bag",                 materials = "5 Bolt of Runecloth, 2 Rugged Leather, 1 Rune Thread", notes = "Pattern: Qia in Everlook (limited)"},
        {skill = 290, item = "Runecloth Gloves",               spell = "Runecloth Gloves",              materials = "4 Bolt of Runecloth, 4 Rugged Leather, 1 Rune Thread", notes = "Pattern: Qia in Everlook (limited)"},
        {skill = 300, item = "MAXIMUM SKILL",                  spell = nil,                               materials = "Congratulations!",                notes = ""},
    },
    -- BLACKSMITHING
    ["Blacksmithing"] = {
        {skill = 1,   item = "Rough Sharpening Stone",     spell = "Rough Sharpening Stone",    materials = "1 Rough Stone"},
        {skill = 30,  item = "Rough Grinding Stone",       spell = "Rough Grinding Stone",      materials = "2 Rough Stone",                 notes = "Save 10"},
        {skill = 65,  item = "Coarse Sharpening Stone",    spell = "Coarse Sharpening Stone",   materials = "1 Coarse Stone"},
        {skill = 75,  item = "Coarse Grinding Stone",      spell = "Coarse Grinding Stone",     materials = "2 Coarse Stone",                notes = "Save these"},
        {skill = 90,  item = "Runed Copper Belt",          spell = "Runed Copper Belt",         materials = "10 Copper Bar"},
        {skill = 100, item = "Silver Rod",                 spell = "Silver Rod",                materials = "1 Silver Bar, 2 Rough Grinding Stone", notes = "Or skip, make Runed Copper Belt"},
        {skill = 105, item = "Runed Copper Belt",          spell = "Runed Copper Belt",         materials = "10 Copper Bar"},
        {skill = 110, item = "Rough Bronze Leggings",      spell = "Rough Bronze Leggings",     materials = "6 Bronze Bar"},
        {skill = 125, item = "Heavy Grinding Stone",       spell = "Heavy Grinding Stone",      materials = "3 Heavy Stone",                 notes = "Keep these"},
        {skill = 140, item = "Patterned Bronze Bracers",   spell = "Patterned Bronze Bracers",  materials = "5 Bronze Bar, 2 Coarse Grinding Stone"},
        {skill = 150, item = "Golden Rod",                 spell = "Golden Rod",                materials = "1 Gold Bar, 2 Coarse Grinding Stone"},
        {skill = 155, item = "Green Iron Leggings",        spell = "Green Iron Leggings",       materials = "8 Iron Bar, 1 Heavy Grinding Stone, 1 Green Dye"},
        {skill = 165, item = "Green Iron Bracers",         spell = "Green Iron Bracers",        materials = "6 Iron Bar, 1 Green Dye"},
        {skill = 190, item = "Golden Scale Bracers",       spell = "Golden Scale Bracers",      materials = "5 Steel Bar, 2 Heavy Grinding Stone", notes = "Keep 6 if Alliance Armorsmith"},
        {skill = 200, item = "Solid Grinding Stone",       spell = "Solid Grinding Stone",      materials = "4 Solid Stone",                 notes = "Keep at least 10"},
        {skill = 210, item = "Heavy Mithril Gauntlet",     spell = "Heavy Mithril Gauntlet",    materials = "6 Mithril Bar, 4 Mageweave Cloth"},
        {skill = 225, item = "Steel Plate Helm",           spell = "Steel Plate Helm",          materials = "14 Steel Bar, 1 Solid Grinding Stone", notes = "Keep 4 if Horde Armorsmith"},
        {skill = 235, item = "Mithril Spurs",              spell = "Mithril Spurs",             materials = "4 Mithril Bar, 3 Solid Grinding Stone", notes = "Plans from AH (limited)"},
        {skill = 250, item = "Dense Sharpening Stone",     spell = "Dense Sharpening Stone",    materials = "1 Dense Stone"},
        {skill = 260, item = "Mithril Spurs",              spell = "Mithril Spurs",             materials = "4 Mithril Bar, 3 Solid Grinding Stone"},
        {skill = 270, item = "Imperial Plate Bracers",     spell = "Imperial Plate Bracers",    materials = "20 Thorium Bar, 1 Star Ruby",   notes = "Quest in Tanaris"},
        {skill = 295, item = "Imperial Plate Boots",       spell = "Imperial Plate Boots",      materials = "34 Thorium Bar, 1 Star Ruby, 1 Aquamarine"},
        {skill = 300, item = "MAXIMUM SKILL",              spell = nil,                           materials = "Congratulations!",            notes = ""},
    },
    -- LEATHERWORKING
    ["Leatherworking"] = {
        {skill = 1,   item = "Light Leather",                spell = "Light Leather",             materials = "3 Ruined Leather Scraps"},
        {skill = 20,  item = "Light Armor Kit",              spell = "Light Armor Kit",           materials = "1 Light Leather"},
        {skill = 45,  item = "Handstitched Leather Cloak",   spell = "Handstitched Leather Cloak", materials = "2 Light Leather, 1 Coarse Thread"},
        {skill = 55,  item = "Embossed Leather Gloves",      spell = "Embossed Leather Gloves",   materials = "3 Light Leather, 2 Coarse Thread"},
        {skill = 100, item = "Fine Leather Belt",            spell = "Fine Leather Belt",         materials = "6 Light Leather, 2 Coarse Thread", notes = "Save for Dark Leather Belt"},
        {skill = 125, item = "Dark Leather Boots",           spell = "Dark Leather Boots",        materials = "4 Medium Leather, 2 Fine Thread, 1 Gray Dye"},
        {skill = 137, item = "Dark Leather Pants",           spell = "Dark Leather Pants",        materials = "12 Medium Leather, 1 Gray Dye, 1 Fine Thread"},
        {skill = 150, item = "Heavy Leather",                spell = "Heavy Leather",             materials = "5 Medium Leather"},
        {skill = 155, item = "Cured Heavy Hide",             spell = "Cured Heavy Hide",          materials = "1 Heavy Hide, 3 Salt",          notes = "Save for later"},
        {skill = 165, item = "Heavy Armor Kit",              spell = "Heavy Armor Kit",           materials = "5 Heavy Leather, 1 Fine Thread"},
        {skill = 180, item = "Barbaric Shoulders",           spell = "Barbaric Shoulders",        materials = "8 Heavy Leather, 1 Cured Heavy Hide, 2 Fine Thread"},
        {skill = 190, item = "Guardian Gloves",              spell = "Guardian Gloves",           materials = "4 Heavy Leather, 1 Cured Heavy Hide, 1 Silken Thread"},
        {skill = 200, item = "Thick Armor Kit",              spell = "Thick Armor Kit",           materials = "5 Thick Leather, 1 Silken Thread"},
        {skill = 205, item = "Nightscape Headband",          spell = "Nightscape Headband",       materials = "5 Thick Leather, 2 Silken Thread"},
        {skill = 235, item = "Nightscape Pants",             spell = "Nightscape Pants",          materials = "14 Thick Leather, 4 Silken Thread"},
        {skill = 250, item = "Nightscape Boots",             spell = "Nightscape Boots",          materials = "16 Thick Leather, 2 Heavy Silken Thread"},
        {skill = 260, item = "Wicked Leather Gauntlets",     spell = "Wicked Leather Gauntlets",  materials = "8 Rugged Leather, 1 Black Dye, 1 Rune Thread", notes = "Pattern: limited supply"},
        {skill = 290, item = "Runic Leather Headband",       spell = "Runic Leather Headband",    materials = "14 Rugged Leather, 10 Runecloth, 1 Rune Thread", notes = "Pattern: Jase Farlane, EPL"},
        {skill = 300, item = "MAXIMUM SKILL",                spell = nil,                           materials = "Congratulations!",              notes = ""},
    },
    -- ALCHEMY
    ["Alchemy"] = {
        {skill = 1,   item = "Minor Healing Potion",       spell = "Minor Healing Potion",      materials = "1 Peacebloom, 1 Silverleaf, 1 Empty Vial", notes = "Keep all"},
        {skill = 60,  item = "Lesser Healing Potion",      spell = "Lesser Healing Potion",     materials = "1 Minor Healing Potion, 1 Briarthorn"},
        {skill = 110, item = "Healing Potion",             spell = "Healing Potion",            materials = "1 Bruiseweed, 1 Briarthorn, 1 Leaded Vial"},
        {skill = 140, item = "Lesser Mana Potion",         spell = "Lesser Mana Potion",        materials = "1 Mageroyal, 1 Stranglekelp, 1 Empty Vial"},
        {skill = 155, item = "Greater Healing Potion",     spell = "Greater Healing Potion",    materials = "1 Liferoot, 1 Kingsblood, 1 Leaded Vial"},
        {skill = 185, item = "Elixir of Agility",          spell = "Elixir of Agility",         materials = "1 Stranglekelp, 1 Goldthorn, 1 Leaded Vial"},
        {skill = 210, item = "Elixir of Greater Defense",  spell = "Elixir of Greater Defense", materials = "1 Steelbloom, 1 Goldthorn, 1 Leaded Vial"},
        {skill = 215, item = "Superior Healing Potion",    spell = "Superior Healing Potion",   materials = "1 Sungrass, 1 Khadgar's Whisker, 1 Crystal Vial"},
        {skill = 230, item = "Elixir of Detect Undead",    spell = "Elixir of Detect Undead",   materials = "1 Arthas' Tears, 1 Crystal Vial"},
        {skill = 265, item = "Superior Mana Potion",       spell = "Superior Mana Potion",      materials = "2 Sungrass, 2 Blindweed, 1 Crystal Vial", notes = "Recipe: limited supply"},
        {skill = 285, item = "Major Healing Potion",       spell = "Major Healing Potion",      materials = "2 Golden Sansam, 1 Mountain Silversage, 1 Crystal Vial", notes = "Recipe: Evie in Everlook"},
        {skill = 300, item = "MAXIMUM SKILL",              spell = nil,                           materials = "Congratulations!",            notes = ""},
    },
    -- ENGINEERING
    ["Engineering"] = {
        {skill = 1,   item = "Rough Blasting Powder",      spell = "Rough Blasting Powder",     materials = "1 Rough Stone",                 notes = "Keep 60"},
        {skill = 30,  item = "Handful of Copper Bolts",    spell = "Handful of Copper Bolts",   materials = "1 Copper Bar",                  notes = "Need ~30"},
        {skill = 50,  item = "Arclight Spanner",           spell = "Arclight Spanner",          materials = "6 Copper Bar",                  notes = "Keep this"},
        {skill = 51,  item = "Rough Copper Bomb",          spell = "Rough Copper Bomb",         materials = "1 Copper Bar, 1 Handful of Copper Bolts, 2 Rough Blasting Powder, 1 Linen Cloth"},
        {skill = 75,  item = "Coarse Blasting Powder",     spell = "Coarse Blasting Powder",    materials = "1 Coarse Stone",                notes = "Keep these"},
        {skill = 90,  item = "Coarse Dynamite",            spell = "Coarse Dynamite",           materials = "3 Coarse Blasting Powder, 1 Linen Cloth"},
        {skill = 100, item = "Silver Contact",             spell = "Silver Contact",            materials = "1 Silver Bar",                  notes = "Or Flying Tiger Goggles"},
        {skill = 105, item = "Bronze Tube",                spell = "Bronze Tube",               materials = "2 Bronze Bar, 1 Weak Flux"},
        {skill = 125, item = "Standard Scope",             spell = "Standard Scope",            materials = "1 Bronze Tube, 1 Moss Agate"},
        {skill = 135, item = "Heavy Blasting Powder",      spell = "Heavy Blasting Powder",     materials = "1 Heavy Stone",                 notes = "Keep 30"},
        {skill = 145, item = "Whirring Bronze Gizmo",      spell = "Whirring Bronze Gizmo",     materials = "2 Bronze Bar, 1 Wool Cloth",    notes = "Keep 15"},
        {skill = 150, item = "Bronze Framework",           spell = "Bronze Framework",          materials = "2 Bronze Bar, 1 Medium Leather, 1 Wool Cloth"},
        {skill = 160, item = "Explosive Sheep",            spell = "Explosive Sheep",           materials = "2 Heavy Blasting Powder, 1 Whirring Bronze Gizmo, 1 Bronze Framework, 2 Wool Cloth", notes = "Keep 5 if Goblin"},
        {skill = 175, item = "Solid Blasting Powder",      spell = "Solid Blasting Powder",     materials = "2 Solid Stone",               notes = "Save for later"},
        {skill = 194, item = "Gyromatic Micro-Adjustor",   spell = "Gyromatic Micro-Adjustor",  materials = "4 Steel Bar",                   notes = "Keep this"},
        {skill = 195, item = "Mithril Tube",               spell = "Mithril Tube",              materials = "3 Mithril Bar",                 notes = "Keep 6 if Gnomish"},
        {skill = 200, item = "Unstable Trigger",           spell = "Unstable Trigger",          materials = "1 Mithril Bar, 1 Mageweave Cloth, 1 Solid Blasting Powder", notes = "Save these"},
        {skill = 215, item = "Mithril Casing",             spell = "Mithril Casing",            materials = "3 Mithril Bar",                 notes = "Save these"},
        {skill = 238, item = "Hi-Explosive Bomb",          spell = "Hi-Explosive Bomb",         materials = "2 Mithril Casing, 1 Unstable Trigger, 2 Solid Blasting Powder"},
        {skill = 250, item = "Dense Blasting Powder",      spell = "Dense Blasting Powder",     materials = "2 Dense Stone"},
        {skill = 260, item = "Thorium Widget",             spell = "Thorium Widget",            materials = "3 Thorium Bar, 1 Runecloth",    notes = "Recipe: limited supply"},
        {skill = 285, item = "Thorium Tube",               spell = "Thorium Tube",              materials = "6 Thorium Bar",                 notes = "Schematic: Xizzer in Everlook"},
        {skill = 300, item = "MAXIMUM SKILL",              spell = nil,                           materials = "Congratulations!",            notes = ""},
    },
    -- ENCHANTING
    ["Enchanting"] = {
        {skill = 1,   item = "Runed Copper Rod",           spell = "Runed Copper Rod",          materials = "1 Copper Rod, 1 Strange Dust, 1 Lesser Magic Essence", notes = "Must make first"},
        {skill = 2,   item = "Enchant Bracer - Minor Health", spell = "Enchant Bracer - Minor Health", materials = "1 Strange Dust"},
        {skill = 50,  item = "Enchant Bracer - Minor Health", spell = "Enchant Bracer - Minor Health", materials = "1 Strange Dust"},
        {skill = 90,  item = "Enchant Bracer - Minor Stamina", spell = "Enchant Bracer - Minor Stamina", materials = "3 Strange Dust"},
        {skill = 100, item = "Runed Silver Rod",           spell = "Runed Silver Rod",          materials = "1 Silver Rod, 6 Strange Dust, 3 Greater Magic Essence, 1 Shadowgem"},
        {skill = 101, item = "Greater Magic Wand",         spell = "Greater Magic Wand",        materials = "1 Simple Wood, 1 Greater Magic Essence"},
        {skill = 110, item = "Enchant Cloak - Minor Agility", spell = "Enchant Cloak - Minor Agility", materials = "1 Lesser Astral Essence", notes = "Limited supply recipe"},
        {skill = 135, item = "Enchant Bracer - Lesser Stamina", spell = "Enchant Bracer - Lesser Stamina", materials = "2 Soul Dust"},
        {skill = 155, item = "Runed Golden Rod",           spell = "Runed Golden Rod",          materials = "1 Golden Rod, 1 Iridescent Pearl, 2 Greater Astral Essence, 2 Soul Dust"},
        {skill = 156, item = "Enchant Bracer - Lesser Strength", spell = "Enchant Bracer - Lesser Strength", materials = "2 Soul Dust", notes = "Limited supply recipe"},
        {skill = 185, item = "Enchant Bracer - Strength", spell = "Enchant Bracer - Strength", materials = "1 Vision Dust"},
        {skill = 200, item = "Runed Truesilver Rod",       spell = "Runed Truesilver Rod",      materials = "1 Truesilver Rod, 1 Black Pearl, 2 Greater Mystic Essence, 2 Vision Dust"},
        {skill = 201, item = "Enchant Bracer - Strength",  spell = "Enchant Bracer - Strength", materials = "1 Vision Dust"},
        {skill = 220, item = "Enchant Cloak - Greater Defense", spell = "Enchant Cloak - Greater Defense", materials = "3 Vision Dust"},
        {skill = 225, item = "Enchant Gloves - Agility",   spell = "Enchant Gloves - Agility",  materials = "1 Lesser Nether Essence, 1 Vision Dust"},
        {skill = 230, item = "Enchant Boots - Stamina",    spell = "Enchant Boots - Stamina",   materials = "5 Vision Dust"},
        {skill = 235, item = "Enchant Chest - Superior Health", spell = "Enchant Chest - Superior Health", materials = "6 Vision Dust"},
        {skill = 250, item = "Lesser Mana Oil",            spell = "Lesser Mana Oil",           materials = "3 Dream Dust, 2 Purple Lotus, 1 Crystal Vial", notes = "Or Bracer - Greater Strength"},
        {skill = 265, item = "Enchant Shield - Greater Stamina", spell = "Enchant Shield - Greater Stamina", materials = "10 Dream Dust", notes = "BoP recipe, limited supply"},
        {skill = 294, item = "Runed Arcanite Rod",         spell = "Runed Arcanite Rod",        materials = "1 Arcanite Rod, 1 Golden Pearl, 10 Illusion Dust, 4 Greater Eternal Essence, 4 Small Brilliant Shard, 2 Large Brilliant Shard"},
        {skill = 295, item = "Enchant Cloak - Superior Defense", spell = "Enchant Cloak - Superior Defense", materials = "8 Illusion Dust", notes = "Formula: Lorelae in Moonglade"},
        {skill = 300, item = "MAXIMUM SKILL",              spell = nil,                           materials = "Congratulations!",            notes = ""},
    },
    -- COOKING
    ["Cooking"] = {
        {skill = 1,   item = "Charred Wolf Meat/Roasted Boar", spell = "Charred Wolf Meat",     materials = "1 Stringy Wolf Meat/Chunk of Boar Meat", notes = "Or Brilliant Smallfish"},
        {skill = 50,  item = "Smoked Bear Meat",           spell = "Smoked Bear Meat",        materials = "1 Bear Meat"},
        {skill = 100, item = "Crab Cake",                  spell = "Crab Cake",               materials = "1 Crawler Meat"},
        {skill = 130, item = "Curiously Tasty Omelet",     spell = "Curiously Tasty Omelet",  materials = "1 Raptor Egg",                  notes = "Recipe: Kendor/Keena"},
        {skill = 175, item = "Roast Raptor",               spell = "Roast Raptor",            materials = "1 Raptor Flesh",                notes = "Recipe: Hammon/Keena"},
        {skill = 225, item = "Undermine Clam Chowder",     spell = "Undermine Clam Chowder",  materials = "2 Zesty Clam Meat, 1 Ice Cold Milk", notes = "Recipe: Jabbey in Tanaris"},
        {skill = 275, item = "Poached Sunscale Salmon",    spell = "Poached Sunscale Salmon", materials = "1 Raw Sunscale Salmon",         notes = "Recipe: Gikkix in Tanaris"},
        {skill = 285, item = "Smoked Desert Dumplings",    spell = "Smoked Desert Dumplings", materials = "1 Sandworm Meat",               notes = "Silithus quest reward"},
        {skill = 300, item = "MAXIMUM SKILL",              spell = nil,                           materials = "Congratulations!",            notes = ""},
    },
    -- FIRST AID
    ["First Aid"] = {
        {skill = 1,   item = "Linen Bandage",              spell = "Linen Bandage",           materials = "1 Linen Cloth"},
        {skill = 40,  item = "Heavy Linen Bandage",        spell = "Heavy Linen Bandage",     materials = "2 Linen Cloth"},
        {skill = 80,  item = "Wool Bandage",               spell = "Wool Bandage",            materials = "1 Wool Cloth"},
        {skill = 115, item = "Heavy Wool Bandage",         spell = "Heavy Wool Bandage",      materials = "2 Wool Cloth"},
        {skill = 150, item = "Silk Bandage",               spell = "Silk Bandage",            materials = "1 Silk Cloth"},
        {skill = 180, item = "Heavy Silk Bandage",       spell = "Heavy Silk Bandage",      materials = "2 Silk Cloth",                  notes = "Manual from vendor"},
        {skill = 210, item = "Mageweave Bandage",          spell = "Mageweave Bandage",        materials = "1 Mageweave Cloth",             notes = "Manual from vendor"},
        {skill = 240, item = "Heavy Mageweave Bandage",    spell = "Heavy Mageweave Bandage", materials = "2 Mageweave Cloth",             notes = "From Doctor quest NPC"},
        {skill = 260, item = "Runecloth Bandage",          spell = "Runecloth Bandage",       materials = "1 Runecloth",                   notes = "From Doctor quest NPC"},
        {skill = 290, item = "Heavy Runecloth Bandage",    spell = "Heavy Runecloth Bandage", materials = "2 Runecloth",                   notes = "From Doctor quest NPC"},
        {skill = 300, item = "MAXIMUM SKILL",              spell = nil,                           materials = "Congratulations!",            notes = ""},
    },
}

-- Colors for professions
PG.colors = {
    ["Tailoring"] = "|cffff80d5",
    ["Blacksmithing"] = "|cffcc9966",
    ["Leatherworking"] = "|cffd49e43",
    ["Alchemy"] = "|cffcd6bff",
    ["Engineering"] = "|cffffcc00",
    ["Enchanting"] = "|cff80c5ff",
    ["Cooking"] = "|cffffcc99",
    ["First Aid"] = "|cffff8080",
}

PG.currentProfession = nil
PG.currentSkill = 0
PG.maxSkill = 0

-- UI Setup
function PG:Init()
    self:SetWidth(290)
    self:SetHeight(150)
    self:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    self:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 32,
        insets = { left = 8, right = 8, top = 8, bottom = 8 }
    })
    self:SetMovable(true)
    self:EnableMouse(true)
    self:RegisterForDrag("LeftButton")
    self:SetScript("OnDragStart", function() self:StartMoving() end)
    self:SetScript("OnDragStop", function() self:StopMovingOrSizing() end)
    self:Hide()
    
    -- Title
    self.title = self:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    self.title:SetPoint("TOP", 0, -12)
    self.title:SetText("|cffffd100Profession Guide|r")
    
    -- Profession name
    self.profText = self:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    self.profText:SetPoint("TOP", 0, -24)
    self.profText:SetText("")
    
    -- Skill level
    self.skillText = self:CreateFontString(nil, "OVERLAY", "GameFontWhite")
    self.skillText:SetPoint("TOP", 0, -38)
    self.skillText:SetText("Skill: --")
    
    -- Item to craft
    self.itemLabel = self:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    self.itemLabel:SetPoint("TOPLEFT", 12, -55)
    self.itemLabel:SetText("|cffffcc00Craft:|r")
    self.itemLabel:SetJustifyH("LEFT")
    
    self.itemText = self:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    self.itemText:SetPoint("TOPLEFT", 60, -55)
    self.itemText:SetWidth(210)
    self.itemText:SetJustifyH("LEFT")
    
    -- Materials
    self.matLabel = self:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    self.matLabel:SetPoint("TOPLEFT", 12, -75)
    self.matLabel:SetText("|cffffcc00Need:|r")
    self.matLabel:SetJustifyH("LEFT")
    
    self.matText = self:CreateFontString(nil, "OVERLAY", "GameFontWhite")
    self.matText:SetPoint("TOPLEFT", 50, -75)
    self.matText:SetWidth(220)
    self.matText:SetJustifyH("LEFT")
    
    -- Notes
    self.noteText = self:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    self.noteText:SetPoint("BOTTOM", 0, 12)
    self.noteText:SetWidth(260)
    self.noteText:SetJustifyH("CENTER")
    
    -- Close button
    self.closeBtn = CreateFrame("Button", nil, self, "UIPanelCloseButton")
    self.closeBtn:SetPoint("TOPRIGHT", -4, -4)
    self.closeBtn:SetScript("OnClick", function()
        self:CancelTicker()
        self:Hide()
    end)
    
    -- Events
    self:RegisterEvent("TRADE_SKILL_SHOW")
    self:RegisterEvent("TRADE_SKILL_CLOSE")
    self:RegisterEvent("TRADE_SKILL_UPDATE")
    self:RegisterEvent("CRAFT_SHOW")
    self:RegisterEvent("CRAFT_CLOSE")
    self:RegisterEvent("CRAFT_UPDATE")
    self:RegisterEvent("SKILL_LINES_CHANGED")
    self:SetScript("OnEvent", function() self:OnEvent(event) end)
    
    -- Slash command
    SLASH_PG1 = "/pg"
    SLASH_PG2 = "/profession"
    SlashCmdList["PG"] = function(msg) self:SlashCommand(msg) end
end

function PG:PositionNextToProfession()
    if TradeSkillFrame and TradeSkillFrame:IsShown() then
        self:ClearAllPoints()
        self:SetPoint("TOPLEFT", TradeSkillFrame, "TOPRIGHT", 10, 0)
    elseif CraftFrame and CraftFrame:IsShown() then
        self:ClearAllPoints()
        self:SetPoint("TOPLEFT", CraftFrame, "TOPRIGHT", 10, 0)
    end
end

function PG:StartTicker()
    if self.ticker or not HAS_CLASSIC_API then return end
    self.ticker = C_Timer.NewTicker(0.5, function()
        if self:IsShown() then
            self:Update()
        else
            self:CancelTicker()
        end
    end)
end

function PG:CancelTicker()
    if self.ticker then
        self.ticker:Cancel()
        self.ticker = nil
    end
end

function PG:OnEvent(event)
    if event == "TRADE_SKILL_SHOW" or event == "CRAFT_SHOW" then
        local prof = self:GetOpenProfession()
        if prof and self.guides[prof] then
            self.currentProfession = prof
            self:PositionNextToProfession()
            self:Show()
            self:Update()
            -- Deferred re-read once skill data settles + live refresh while crafting
            if HAS_CLASSIC_API then
                C_Timer.After(0, function()
                    if self:IsShown() then self:Update() end
                end)
                self:StartTicker()
            end
        end
    elseif event == "TRADE_SKILL_UPDATE" or event == "CRAFT_UPDATE" then
        if self:IsShown() then
            self:Update()
        end
    elseif event == "SKILL_LINES_CHANGED" then
        if self:IsShown() then
            self:Update()
        end
    elseif event == "TRADE_SKILL_CLOSE" or event == "CRAFT_CLOSE" then
        self:CancelTicker()
        self:Hide()
    end
end

function PG:GetOpenProfession()
    if TradeSkillFrame and TradeSkillFrame:IsShown() then
        local skillName = TradeSkillFrameTitleText and TradeSkillFrameTitleText:GetText()
        if skillName then
            -- Remove skill level numbers from title
            skillName = string.gsub(skillName, " %(%d+/%d+%)", "")
            skillName = string.gsub(skillName, " %d+", "")
            skillName = string.gsub(skillName, "^%s+", "")
            skillName = string.gsub(skillName, "%s+$", "")
            return skillName
        end
    end
    if CraftFrame and CraftFrame:IsShown() then
        local craftName = CraftFrameTitleText and CraftFrameTitleText:GetText()
        if craftName then
            craftName = string.gsub(craftName, " %(%d+/%d+%)", "")
            craftName = string.gsub(craftName, " %d+", "")
            craftName = string.gsub(craftName, "^%s+", "")
            craftName = string.gsub(craftName, "%s+$", "")
            return craftName
        end
    end
    return nil
end

function PG:GetProfessionSkill(profession)
    -- ClassicAPI path: id-keyed lookup returns (curRank, maxRank, tempBonus)
    local skillID = self.skillIDs[profession]
    if HAS_CLASSIC_API and skillID then
        local cur, maxRank, modifier = C_SpellBook.GetSkillLineRank(skillID)
        if cur then return cur, maxRank, modifier or 0 end
        return nil
    end
    -- Stock 1.12 fallback: walk the skill window by position
    local numSkills = GetNumSkillLines()
    for i = 1, numSkills do
        local skillName, isHeader, _, skillRank, _, _, skillMaxRank = GetSkillLineInfo(i)
        if skillName == profession and not (isHeader == true or isHeader == 1) then
            return skillRank, skillMaxRank, 0
        end
    end
    return nil
end

function PG:GetRecommendation(profession, skill)
    local guide = self.guides[profession]
    if not guide then return nil end
    
    local rec = guide[1]
    for i = 1, table.getn(guide) do
        if guide[i].skill <= skill then
            rec = guide[i]
        else
            break
        end
    end
    return rec
end

function PG:Update()
    if not self.currentProfession then return end
    
    local skill, maxSkill, bonus = self:GetProfessionSkill(self.currentProfession)
    local color = self.colors[self.currentProfession] or "|cffffffff"
    self.profText:SetText(color .. self.currentProfession .. "|r")

    if not skill then
        self.skillText:SetText("|cffff8080Not learned yet|r")
        self.itemText:SetText("")
        self.matText:SetText("")
        self.noteText:SetText("")
        return
    end

    self.currentSkill = skill
    self.maxSkill = maxSkill

    if (bonus or 0) > 0 then
        self.skillText:SetText(string.format("Skill: |cff00ff00%d|r|cff00ccff(+%d)|r / |cffffffff%d|r", skill, bonus, maxSkill))
    else
        self.skillText:SetText(string.format("Skill: |cff00ff00%d|r / |cffffffff%d|r", skill, maxSkill))
    end

    local rec = self:GetRecommendation(self.currentProfession, skill + (bonus or 0))
    if not rec then return end
    
    if rec.spell then
        self.itemText:SetText(rec.item)
        self.matText:SetText(rec.materials)
        self.noteText:SetText(rec.notes or "")
    else
        self.itemText:SetText("|cff00ff00" .. rec.item .. "|r")
        self.matText:SetText(rec.materials)
        self.noteText:SetText("")
    end
    
    -- Adjust height based on content
    local height = 115
    if rec.notes and rec.notes ~= "" then
        height = 135
    end
    self:SetHeight(height)
end

function PG:SlashCommand(msg)
    local cmd = string.lower(msg or "")
    
    if cmd == "show" or cmd == "" then
        if self:IsShown() then
            self:CancelTicker()
            self:Hide()
        else
            -- Try to detect current profession
            local prof = self:GetOpenProfession()
            if prof and self.guides[prof] then
                self.currentProfession = prof
                self:Show()
                self:Update()
                if HAS_CLASSIC_API then
                    C_Timer.After(0, function()
                        if self:IsShown() then self:Update() end
                    end)
                    self:StartTicker()
                end
            elseif DEFAULT_CHAT_FRAME then
                DEFAULT_CHAT_FRAME:AddMessage("|cffffd100[ProfessionGuide]|r Open a profession window first.")
            end
        end
    elseif cmd == "hide" then
        self:CancelTicker()
        self:Hide()
    elseif cmd == "reset" then
        self:ClearAllPoints()
        self:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    elseif cmd == "list" then
        if DEFAULT_CHAT_FRAME then
            DEFAULT_CHAT_FRAME:AddMessage("|cffffd100[ProfessionGuide]|r Supported professions:")
            for name, _ in pairs(self.guides) do
                local color = self.colors[name] or "|cffffffff"
                DEFAULT_CHAT_FRAME:AddMessage("  " .. color .. name .. "|r")
            end
        end
    end
end

-- Initialize
PG:Init()

if DEFAULT_CHAT_FRAME then
    local mode = HAS_CLASSIC_API and "|cff00ff00ClassicAPI enhanced|r" or "|cffffcc00stock 1.12|r"
    DEFAULT_CHAT_FRAME:AddMessage("|cffffd100[ProfessionGuide]|r Loaded (" .. mode .. "). Type /pg to toggle. Supported: Tailoring, Blacksmithing, Leatherworking, Alchemy, Engineering, Enchanting, Cooking, First Aid")
end
