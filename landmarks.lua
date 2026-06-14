local landmarks = {}

local promoTiles = {
    ['The Shire'] = {guid = "b645f6", toAdd = false},
    ['Grond'] = {guid = "87f456", toAdd = false}
}

local ZONE_GUID = "3d49e3"
local LANDMARKS_GUID = "479002"
local slots = {"cccc28", "16ed95", "25ca85"}

--- Refills empty landmark slots with cards from the deck
function landmarks.refill()
    local deck = landmarks.getDeck()
    if not deck then return end

    for i = 1, 3 do
        local slot = getObjectFromGUID(slots[i])
        if landmarks.isEmpty(slot) then
            local pos = slot.getPosition()

            if deck.type == "Deck" then
                local tile = deck.takeObject({position = pos, flip = true, smooth = true})
                tile.memo = "Landmark"
                if deck.remainder then
                    deck = deck.remainder
                end
                wait(0.2)
            elseif deck.type == "Card" then
                deck.flip()
                deck.setPositionSmooth(pos, false, false)
                deck.memo = "Landmark"
                wait(0.2)
                break
            end
            --wait(0.2)
        end
    end
end

--- Checks if a landmark slot is empty (contains no cards)
-- @param slot table The slot object to check
-- @return boolean Whether the slot is empty
function landmarks.isEmpty(slot)
    if not slot then return false end
    local cards = slot.getObjects()

    for _, obj in ipairs(cards) do
        if obj.type == "Card" then return false end
    end
    return true
end

--- Shuffles the landmarks deck
function landmarks.shuffle()
    local deck = landmarks.getDeck()
    if not deck then
        local colors = require("colors")
        printToAll("Landmarks deck not found", colors["Red"])
        return
    end
    if deck.type ~= "Deck" then return end
    deck.shuffle()
end

--- Adds promotional tiles to the landmarks deck based on game settings
-- @param tiles table Configuration table with shire and grond boolean flags
-- @return boolean Whether any tiles were added
function landmarks.addPromoTiles(tiles)
    promoTiles['The Shire'].toAdd = tiles.shire or false
    promoTiles['Grond'].toAdd = tiles.grond or false

    local deck = landmarks.getDeck()
    if not deck then return end

    local deckPos = deck.getPosition()
    local added = false

    for _, tile in pairs(promoTiles) do
        if tile.toAdd then
            local obj = getObjectFromGUID(tile.guid)
            if not obj then break end

            if not obj.is_face_down then
                obj.flip()
            end
            obj.setPositionSmooth(deckPos, false, true)
            added = true
            --print(name .. " added to Landmarks deck", "White")
            wait(0.2)
        end
    end
    if not added then return false end

    wait(0.2)
    landmarks.shuffle()
    return added
end

function landmarks.getDeck()
    local zone = getObjectFromGUID(ZONE_GUID)
    for _, obj in ipairs(zone.getObjects()) do
        if obj.type == "Deck" or obj.type == "Card" then
            return obj
        end
    end
end

return landmarks