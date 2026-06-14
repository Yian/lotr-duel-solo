--- Alliance management module for handling race alliances and their abilities
local alliances = {
    ["Dwarves"] = {bag = "43fbbc", pos = {-7.38, 2, 13.80}, abils = {}},
    ["Elves"] = {bag = "b83a2f", pos = {-4.46, 2, 13.96}, abils = {}},
    ["Hobbits"] = {bag = "dca372", pos = {-1.54, 2, 14.18}, abils = {}},
    ["Humans"] = {bag = "734d6a", pos = {1.39, 2, 14.16}, abils = {}},
    ["Ents"] = {bag = "45fa8b", pos = {4.32, 2, 13.99}, abils = {}},
    ["Wizards"] = {bag = "5163f9", pos = {7.24, 2, 13.82}, abils = {}},
}

local alliance = {}

local raceMap = {"Elves", "Dwarves", "Hobbits", "Humans", "Ents", "Wizards"}

-- Alliance abilities configuration table
local allianceAbilities = {
    ["Elves"] = {
        {name = "Turn", color = "Yellow", passive = true},
        {name = "AnyRegion", color = "Red", passive = true},
        {name = "Skill", color = nil, passive = false}
    },
    ["Dwarves"] = {
        {name = "NoCost", color = "Landmark", passive = true},
        {name = "Turn", color = "Landmark", passive = true},
        {name = "Movements", color = "Green", passive = true}
    },
    ["Hobbits"] = {
        {name = "Eagle", color = nil, passive = false},
        {name = "NewUnit", color = "Blue", passive = true},
        {name = "Chaining", color = nil, passive = false}
    },
    ["Humans"] = {
        {name = "Quest", amount = 1, color = "Yellow", passive = true},
        {name = "AddUnit", color = "Red", passive = true},
        {name = "SellMultiplier", color = nil, passive = false}
    },
    ["Ents"] = {
        {name = "Turn", color = nil, passive = false},
        {name = "FortDestroy", color = nil, passive = false},
        {name = "TripleManeuver", color = nil, passive = false}
    },
    ["Wizards"] = {
        {name = "Quest", amount = 2, color = nil, passive = false},
        {name = "Units", color = nil, passive = false},
        {name = "PlayDiscard", color = nil, passive = false}
    }
}

--- Deals alliance tokens from their bags to the board
function alliance.deal()
    local colors = require("colors")
    for name, race in pairs(alliances) do
        local bag = getObjectFromGUID(race.bag)
        if not bag then broadcastToAll("Bag with " .. name .. " not found", colors["Yellow"]) return end
        -- Shuffle the bag and take all tokens
        bag.shuffle()
        wait(0.1)
        for _, token in ipairs(bag.getObjects()) do
            local obj = bag.takeObject({position = race.pos, rotation = {0, 180, 0}, smooth = false})
            obj.memo = "Alliance"
            --wait(0.1)
        end
        bag.destruct()
    end
end

function alliance.getAbility(race, index)
    return allianceAbilities[race] and allianceAbilities[race][index]
end

function alliance.getAbilityName(race, index)
    local abilityData = allianceAbilities[race] and allianceAbilities[race][index]
    return abilityData and abilityData.name
end

function alliance.getAbilityColor(race, abilityName)
    local abilities = allianceAbilities[race]
    if not abilities then return nil end

    for _, ability in ipairs(abilities) do
        if ability.name == abilityName and ability.passive then
            return ability.color
        end
    end
    return nil
end

function alliance.getAlliance(index)
    return raceMap[tonumber(index)]
end

setmetatable(alliances, { __index = alliance})

return alliances