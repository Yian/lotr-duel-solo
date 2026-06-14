local chapters = {}

local CHAPTER_GUIDS = {
    [1] = "cce416",
    [2] = "552bb0",
    [3] = "e6de41"
}

local DISCARD_GUID = "7475b2"

--- Deals cards from the specified chapter deck to the table in predefined layouts and returns the last card dealt
-- @param chapter_num number The chapter number (1, 2, or 3) to deal cards from
function chapters.deal(chapter_num)
    local deck = getObjectFromGUID(CHAPTER_GUIDS[chapter_num])
    if not deck then
        local colors = require("colors")
        broadcastToAll("Deck for Chapter " .. chapter_num .. " not found", colors["Red"])
        return
    end

    local lastCard
    local posY = -7.2
    local posZ = 2.2 --2.8
    local offsetX = 4.6
    if chapter_num == 1 then
        local cardsInRow = 2
        local toFlip = true
        for row = 1, 5 do
            for cardNum = 1, cardsInRow do
                local posX = cardNum * offsetX - cardsInRow * offsetX / 2 - offsetX / 2
                lastCard = deck.takeObject({position = {posX, posZ, posY}, flip = toFlip})
                wait(0.1)
            end
            toFlip = not toFlip
            posY = posY - 3
            posZ = posZ + 0.1
            cardsInRow = cardsInRow + 1
            --wait(0.3)
        end
    elseif chapter_num == 2 then
        local cardsInRow = 6
        local toFlip = true
        for row = 1, 5 do
            for cardNum = 1, cardsInRow do
                local posX = cardNum * offsetX - cardsInRow * offsetX / 2 - offsetX / 2
                lastCard = deck.takeObject({position = {posX, posZ, posY}, flip = toFlip})
                wait(0.1)
            end
            toFlip = not toFlip
            posY = posY - 3
            posZ = posZ + 0.1
            cardsInRow = cardsInRow - 1
            --wait(0.3)
        end
    else
        local layoutPattern = {2, 3, 4, 2, 4, 3, 2}
        local toFlip = true
        for row, cardsInRow in ipairs(layoutPattern) do
            if row == 4 then
                for cardNum = 1, cardsInRow do
                    local posX = cardNum * offsetX * 2 - cardsInRow * offsetX - offsetX
                    deck.takeObject({position = {posX, posZ, posY}, flip = toFlip})
                    wait(0.1)
                end
            else
                for cardNum = 1, cardsInRow do
                    local posX = cardNum * offsetX - cardsInRow * offsetX / 2 - offsetX / 2
                    lastCard = deck.takeObject({position = {posX, posZ, posY}, flip = toFlip})
                    wait(0.1)
                end
            end
            toFlip = not toFlip
            posY = posY - 3
            posZ = posZ + 0.1
            cardsInRow = cardsInRow - 1
            --wait(0.3)
        end
    end
    chapters.discard(chapter_num)
    return lastCard
end

--- Shuffles the specified chapter deck
-- @param chapter_num number The chapter number (1, 2, or 3) to shuffle
function chapters.shuffle(chapter_num)
    local deck = getObjectFromGUID(CHAPTER_GUIDS[chapter_num])
    if not deck then
        local colors = require("colors")
        broadcastToAll("Deck for Chapter " .. chapter_num .. " not found", colors["Red"])
        return
    end
    deck.shuffle()
end

--- Moves the specified chapter deck to the discard pile and centers remaining decks
-- @param chapter_num number The chapter number (1, 2, or 3) to discard
function chapters.discard(chapter_num)
    local deck = getObjectFromGUID(CHAPTER_GUIDS[chapter_num])
    if not deck then
        local colors = require("colors")
        broadcastToAll("Deck for Chapter " .. chapter_num .. " not found.", colors["Red"])
        return
    end
    if chapter_num == 1 then
        deck.setName("[FAC51C]Discard Pile[-]")
        deck.setDescription("Right-click and select 'Search' to view cards secretly.")
    end

    local discardPos = getObjectFromGUID(DISCARD_GUID).getPosition()
    deck.setPositionSmooth({discardPos.x, discardPos.y + 0.2, discardPos.z}, false, false)
    wait(0.1)
    centerDecks(chapter_num)
end

--- Centers the remaining chapter decks after one has been discarded
-- @param chapter_num number The chapter number that was discarded
function centerDecks(chapter_num)
    for i = chapter_num + 1, 3 do
        local deck = getObjectFromGUID(CHAPTER_GUIDS[i])
        if deck then
            local pos = deck.getPosition()
            local localPosX = pos.x - 4.6 / 2
            deck.setPositionSmooth({localPosX, pos.y, pos.z}, false, false)
        end
    end
end

return chapters