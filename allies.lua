local allies = {}

local ALLIES_GUIDS = {
    ["Fellowship"] = "997d96",
    ["Sauron"] = "4a74d5",
}
local ZONES_GUIDS = {"964d61", "1abe3e"}

local GAME_BOX_GUID = "85406c"
local RULES_GUID = "11d900"
local POWER_TOKEN_GUID = "7eaeec"

local TOKEN_LAYOUT_X = 4.54
local TOKEN_LAYOUT_Y = 1.86
local TOKEN_LAYOUT_Z = {-9.35, -9.35, -15.48}

local PLAYER_TOKEN_POS = {16.82, 1.75, -23.60}

local ALLY_SLOT_ALPHA = {
    ["Fellowship"] = 0.2,
    ["Sauron"] = 0.43
}
function allies.getDeck(side)
    local deck = getObjectFromGUID(ALLIES_GUIDS[side])
    if not deck then
        local colors = require("colors")
        broadcastToAll(side .. " Ally deck not found", colors["Red"])
        return
    end
    return deck
end


function allies.shuffle()
    for team, _ in pairs(ALLIES_GUIDS) do
        local deck = allies.getDeck(team)
        if deck then
            deck.shuffle()
        end
    end
end

function allies.dealPowerTokens()
    local token = getObjectFromGUID(POWER_TOKEN_GUID)
    if not token then
        local colors = require("colors")
        broadcastToAll("Power token(s) not found", colors["Red"])
        return
    end

    for i = 1, 2 do
        token.takeObject({
            position = {(i == 1) and -PLAYER_TOKEN_POS[1] or PLAYER_TOKEN_POS[1], PLAYER_TOKEN_POS[2], PLAYER_TOKEN_POS[3]},
            smooth = true,
        })
    end
end

function allies.setupPowerTokens(chapter_num)
    local token = getObjectFromGUID(POWER_TOKEN_GUID)
    if not token then
        local colors = require("colors")
        broadcastToAll("Power token(s) not found", colors["Red"])
        return
    end

    for i = 1, 2 do
        token.takeObject({
            position = {(i == 1) and -TOKEN_LAYOUT_X or TOKEN_LAYOUT_X, TOKEN_LAYOUT_Y, TOKEN_LAYOUT_Z[chapter_num]},
            smooth = true,
        })
    end
end

function allies.showExpansion()
    for _, guid in ipairs(ZONES_GUIDS) do
        for _, obj in ipairs(getObjectFromGUID(guid).getObjects()) do
            if obj.type == "Tile" then
                obj.setColorTint({r = 1, g = 1, b = 1, a = ALLY_SLOT_ALPHA[obj.getGMNotes()]})
            end
        end
    end
end

function allies.removeExpansion()
    local sheets = getObjectsWithTag("Allies Sheet")
    for _, sheet in ipairs(sheets) do
        sheet.destruct()
    end

    local gamebox = getObjectFromGUID(GAME_BOX_GUID)
    if not gamebox then return end

    local rules = getObjectFromGUID(RULES_GUID)
    if rules then rules.setLock(false) gamebox.putObject(rules) end

    local cards = getObjectsWithTag("Ally Card")
    for _, obj in ipairs(cards) do
        if obj.type == "Deck" then
            gamebox.putObject(obj)
        end
    end
    local tokens = getObjectsWithTag("Power Token")
    for _, obj in ipairs(tokens) do
        gamebox.putObject(obj)
    end
end

return allies