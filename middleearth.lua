--- Middle-earth board management module for handling regions and units
local middleearth = {
    ["99fa90"] = {name = "Enedwaith", effect = "fd216d"},
    ["449256"] = {name = "Gondor", effect = "46d523"},
    ["80d93f"] = {name = "Rohan", effect = "5ab49b"},
    ["9e8841"] = {name = "Lindon", effect = "56735d"},
    ["c78a97"] = {name = "Rhovanion", effect = "5cc866"},
    ["e80bf4"] = {name = "Arnor", effect = "b4cd80"},
    ["33798b"] = {name = "Mordor", effect = "fecd05"}
}

local board = {}

local unitSlots = {
    x = {13.12, 12.31, 11.52, 10.72, 9.91},
    y = 1.9,
    z = {5.81, 4.47, 3.12}
}

--- Initializes unit positions on the board
function board.initUnits()
    for _, unit in ipairs(getObjectsWithTag("Unit")) do
        if unit.type ~= "Scripting" then
            local index = tonumber(unit.getGMNotes())
            if index then
                local side = unit.hasTag("Fellowship") and -1 or 1
                local slotIndex = ((index - 1) % #unitSlots.x) + 1
                local row = math.floor((index - 1) / #unitSlots.x)
                local slotPos = {
                    unitSlots.x[slotIndex] * side,
                    unitSlots.y,
                    unitSlots.z[row + 1]
                }
                unit.setTable('slotPos', slotPos)
            end
        end
    end
end

function board.hasConflicts()
    -- Check all regions for conflicts
    for guid, _ in pairs(middleearth) do
        local region = getObjectFromGUID(guid)
        if region and region.call("getConflict") then
            return true
        end
    end
    return false
end

function board.getUnitsCountInRegion(player_name, region_guid)
    local count = 0
    local zone = getObjectFromGUID(region_guid)
    if zone then
        for _, obj in ipairs(zone.getObjects()) do
            if obj.hasTag(player_name) then
                count = count + 1
            end
        end
    end
    return count
end

setmetatable(middleearth, { __index = board})

return middleearth