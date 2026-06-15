-- Solo bot logic (Solo Variant 1.3 by Tommaso_Martinoli)
-- Physical: moves the selected chapter card automatically. Unit/quest/coin effects announced in chat.

local bot = {}
local players = require("players")

-- ================================================================
-- DATA
-- ================================================================

local SOLO_CHARACTERS = {
    ["Witch-King"]   = { power = "unit",      repeatSym = "ring", preferred = {"Red"} },
    ["Galadriel"]    = { power = "unit",      repeatSym = "ring", preferred = {"Red"} },
    ["Tom Bombadil"] = { power = "coins3",    repeatSym = nil,    preferred = {} },
    ["Saruman"]      = { power = "move2",     repeatSym = "ring", preferred = {"Green"} },
    ["Elrond"]       = { power = "move2",     repeatSym = "ring", preferred = {"Green"} },
    ["Smaug"]        = { power = "coins",     repeatSym = nil,    preferred = {"Yellow"} },
    ["Sauron"]       = { power = "unit",      repeatSym = "ring", preferred = {"Blue"} },
    ["Gandalf"]      = { power = "unit",      repeatSym = "ring", preferred = {"Blue"} },
    ["Eowyn's Stew"] = { power = "unitcoins", repeatSym = "ring", preferred = {"Blue"} },
}

-- 12 Decision cards from PDF page 11.
-- dir "LR" = evaluate chapter cards left→right, "RL" = right→left.
-- priority = ordered list of preferred colors; "Preferred" = character's own preferred color(s).
-- repeat_ = symbol that triggers a repeat turn if it matches the character's repeatSym.
local DECISION_CARDS = {
    { dir = "LR", priority = {"Preferred", "BlueRed", "Green"},     repeat_ = "ring" },
    { dir = "RL", priority = {"Red",       "BlueRed", "Preferred"}, repeat_ = "ring" },
    { dir = "LR", priority = {"BlueRed",   "Green",   "Preferred"}, repeat_ = "ring" },
    { dir = "RL", priority = {"Preferred", "Red",     "BlueRed"},   repeat_ = "ring" },
    { dir = "LR", priority = {"BlueRed",   "Green",   "Preferred"}, repeat_ = "ring" },
    { dir = "RL", priority = {"Preferred", "Red",     "BlueRed"},   repeat_ = "ring" },
    { dir = "LR", priority = {"BlueRed",   "Red",     "Preferred"}, repeat_ = "ring" },
    { dir = "RL", priority = {"Preferred", "Green",   "BlueRed"},   repeat_ = "ring" },
    { dir = "LR", priority = {"Green",     "Red",     "Preferred"}, repeat_ = "ring" },
    { dir = "RL", priority = {"Preferred", "Green",   "Red"},        repeat_ = "ring" },
    { dir = "LR", priority = {"Green",     "Red",     "Preferred"}, repeat_ = "ring" },
    { dir = "RL", priority = {"Preferred", "Green",   "Red"},        repeat_ = "ring" },
}

local LANDMARK_SLOT_GUIDS = {"cccc28", "16ed95", "25ca85"}
local LANDMARK_BASE_COST  = {7, 5, 2}

local REGION_ZONE_GUIDS = {"e80bf4", "449256", "80d93f", "9e8841", "c78a97", "99fa90", "33798b"}
local REGION_NAMES = {
    ["e80bf4"] = "Arnor",      ["449256"] = "Gondor",    ["80d93f"] = "Rohan",
    ["9e8841"] = "Lindon",     ["c78a97"] = "Rhovanion", ["99fa90"] = "Enedwaith",
    ["33798b"] = "Mordor",
}

local CHAPTER_ZONE_GUID = "6f7947"

local DECISION_FACE_URL = "https://steamusercontent-a.akamaihd.net/ugc/20923624575914272/9CEB4F8DA2D2944CE88526C8646C2344B0CBEA4D/"
local DECISION_BACK_URL = "https://steamusercontent-a.akamaihd.net/ugc/20923624575914708/3B38C270B191798F34356ACE05F6FEFF22035B95/"

-- ================================================================
-- STATE
-- ================================================================

local soloDeck    = {}   -- indices into DECISION_CARDS, face-down stack
local soloDiscard = {}   -- indices that have been played
local physCards   = {}   -- cardIndex (1-12) → TTS object reference

-- ================================================================
-- INTERNAL HELPERS
-- ================================================================

local function msg(text)
    broadcastToAll("[BOT] " .. text, {r = 0.7, g = 0.5, b = 1.0})
end

local function deckShuffle(t)
    for i = #t, 2, -1 do
        local j = math.random(i)
        t[i], t[j] = t[j], t[i]
    end
end

-- ================================================================
-- PHYSICAL DECK MANAGEMENT
-- ================================================================

local function initDeckOrder()
    soloDeck = {}
    soloDiscard = {}
    for i = 1, #DECISION_CARDS do soloDeck[i] = i end
    deckShuffle(soloDeck)
end

-- Flips a single physical card; safe even if the reference is stale.
local function flipPhysCard(idx)
    local obj = physCards[idx]
    if obj and not obj.isDestroyed() then
        obj.flip()
    end
end

-- Draw the next decision card: advances Lua deck, flips physical card.
-- If deck empty, reshuffles discard and flips all face-up cards back down first.
local function drawCard()
    if #soloDeck == 0 then
        if #soloDiscard == 0 then return nil, nil end
        msg("Decision deck empty — reshuffling.")
        -- Flip all played physical cards back face-down
        for _, idx in ipairs(soloDiscard) do
            local obj = physCards[idx]
            if obj and not obj.isDestroyed() and not obj.is_face_down then
                obj.flip()
            end
        end
        soloDeck    = soloDiscard
        soloDiscard = {}
        deckShuffle(soloDeck)
    end

    local idx = table.remove(soloDeck, 1)
    table.insert(soloDiscard, idx)
    flipPhysCard(idx)
    return DECISION_CARDS[idx], idx
end

-- ================================================================
-- CHAPTER CARD SELECTION
-- ================================================================

-- Rows are 3 Z-units apart. Face-up rows alternate with face-down rows.
-- For all chapters, the bot always takes from the most-negative-Z face-up row:
-- the table has a fixed south-to-north orientation and all chapters clear south→north.
local CHAPTER_ROW_SPACING = 3.0

local function getChapterCards()
    local zone = getObjectFromGUID(CHAPTER_ZONE_GUID)
    if not zone then return {} end
    local faceUp = {}
    for _, obj in ipairs(zone.getObjects()) do
        if obj.type == "Card" and not obj.is_face_down then
            local pos = obj.getPosition()
            table.insert(faceUp, {obj = obj, x = pos.x, z = pos.z, name = obj.getName()})
        end
    end
    if #faceUp == 0 then return {} end

    local minZ = faceUp[1].z
    for _, c in ipairs(faceUp) do
        if c.z < minZ then minZ = c.z end
    end

    local HALF = CHAPTER_ROW_SPACING * 0.5
    local cards = {}
    for _, c in ipairs(faceUp) do
        if math.abs(c.z - minZ) < HALF then table.insert(cards, c) end
    end

    table.sort(cards, function(a, b) return a.x < b.x end)
    return cards
end

local function cardMatchesPriority(obj, priorityColor, preferred)
    if priorityColor == "Preferred" then
        for _, pc in ipairs(preferred) do
            if obj.hasTag(pc) then return true end
        end
        return false
    elseif priorityColor == "BlueRed" then
        return obj.hasTag("Blue") or obj.hasTag("Red")
    else
        return obj.hasTag(priorityColor)
    end
end

local function findBotCard(decision, charData, chapterCount)
    local cards = getChapterCards()
    if #cards == 0 then return nil end
    local names = {}
    for _, c in ipairs(cards) do names[#names+1] = (c.name ~= "" and c.name or "?") .. "(z=" .. string.format("%.1f", c.z) .. ")" end
    msg("Ch" .. tostring(chapterCount) .. " available: " .. table.concat(names, ", "))

    local ordered = {}
    if decision.dir == "LR" then
        for i = 1, #cards do ordered[i] = cards[i] end
    else
        for i = #cards, 1, -1 do table.insert(ordered, cards[i]) end
    end

    local side = decision.dir == "LR" and "LEFT" or "RIGHT"
    local ordinals = {"1st", "2nd", "3rd"}

    for _, priorityColor in ipairs(decision.priority) do
        for pos, entry in ipairs(ordered) do
            if cardMatchesPriority(entry.obj, priorityColor, charData.preferred) then
                local ordinal  = ordinals[pos] or (pos .. "th")
                local label    = priorityColor == "Preferred"
                    and table.concat(charData.preferred, "/") .. " (preferred)"
                    or priorityColor
                local nameHint = entry.name ~= "" and (" (" .. entry.name .. ")") or ""
                return { desc = label .. " — " .. ordinal .. " from " .. side .. nameHint, colorHint = priorityColor, obj = entry.obj }
            end
        end
    end

    -- Fallback: first card in scan direction, any color
    local first    = ordered[1]
    local nameHint = first and first.name ~= "" and (" (" .. first.name .. ")") or ""
    return { desc = "any card — 1st from " .. side .. nameHint .. " (no priority match)", colorHint = nil, obj = first and first.obj }
end

local CARD_COLOUR_TAGS = {"Red", "Blue", "Green", "Yellow", "Skill"}

local function getCardZoneKey(obj)
    for _, colour in ipairs(CARD_COLOUR_TAGS) do
        if obj.hasTag(colour) then return colour end
    end
    return "Skill"  -- default grey cards to skill zone
end

-- Coloured player board objects that have the card column snap points
local PLAYER_BOARD_GUIDS = {["Red"] = "3f2e6b", ["Yellow"] = "97091a"}

local function placeCardInBotZone(obj, botSide)
    local zoneKey  = getCardZoneKey(obj)
    local zoneGuid = players[botSide].playZones[zoneKey]
    local zone     = getObjectFromGUID(zoneGuid)
    if not zone then
        msg("Could not find " .. zoneKey .. " zone for bot.")
        return
    end
    local zonePos = zone.getPosition()

    -- Find nearest snap point on the player board to the zone centre
    local target
    local board = getObjectFromGUID(PLAYER_BOARD_GUIDS[botSide])
    if board then
        local best, bestDist = nil, math.huge
        for _, snap in ipairs(board.getSnapPoints()) do
            local wp = board.positionToWorld(snap.position)
            local dx = wp.x - zonePos.x
            local dz = wp.z - zonePos.z
            local dist = dx*dx + dz*dz
            if dist < bestDist then bestDist = dist; best = wp end
        end
        if best then target = {best.x, best.y + 0.3, best.z} end
    end
    if not target then
        target = {zonePos.x, zonePos.y + 0.5, zonePos.z}
    end

    obj.setPositionSmooth(target, false, false)
    msg("Placed " .. (obj.getName() ~= "" and obj.getName() or "card") .. " in " .. zoneKey .. " zone.")
end

-- ================================================================
-- REGION ANALYSIS (for unit placement advice)
-- ================================================================

local function getRegionData(botSide)
    local result = {}
    for _, guid in ipairs(REGION_ZONE_GUIDS) do
        local zone = getObjectFromGUID(guid)
        if zone then
            local botU, playerU, botFort, playerFort = 0, 0, false, false
            for _, obj in ipairs(zone.getObjects()) do
                if obj.hasTag("Unit") then
                    if obj.hasTag(botSide) then botU = botU + 1 else playerU = playerU + 1 end
                elseif obj.hasTag("Fortress") then
                    if obj.hasTag(botSide) then botFort = true else playerFort = true end
                end
            end
            table.insert(result, {
                name = REGION_NAMES[guid],
                botU = botU, playerU = playerU,
                botFort = botFort, playerFort = playerFort,
            })
        end
    end
    return result
end

local function advisePlacement(botSide, numUnits)
    local regions  = getRegionData(botSide)
    local botCount = 0
    for _, r in ipairs(regions) do
        if r.botU > 0 or r.botFort then botCount = botCount + 1 end
    end

    -- Priority 1: 7th region → Conquer Victory
    if botCount == 6 then
        for _, r in ipairs(regions) do
            if r.botU == 0 and not r.botFort then
                msg("  ↳ " .. r.name .. " → CONQUER VICTORY! (" .. numUnits .. " unit(s))")
                return
            end
        end
    end
    -- Priority 2: no bot presence at all
    for _, r in ipairs(regions) do
        if r.botU == 0 and not r.botFort then
            msg("  ↳ " .. r.name .. " (no bot presence, " .. numUnits .. " unit(s))")
            return
        end
    end
    -- Priority 3: contest player, no player fortress
    for _, r in ipairs(regions) do
        if r.playerU > 0 and r.playerU <= numUnits and not r.playerFort then
            msg("  ↳ " .. r.name .. " (contest — player has no fortress, " .. numUnits .. " unit(s))")
            return
        end
    end
    -- Priority 4: contest player, with player fortress
    for _, r in ipairs(regions) do
        if r.playerU > 0 and r.playerU <= numUnits then
            msg("  ↳ " .. r.name .. " (contest — player has fortress, " .. numUnits .. " unit(s))")
            return
        end
    end
    -- Priority 5: roll die
    local roll = math.random(#regions)
    msg("  ↳ No clear target — roll die → " .. regions[roll].name .. " (" .. numUnits .. " unit(s))")
end

-- ================================================================
-- LANDMARK CHECK
-- ================================================================

local function getAvailableLandmarks()
    local available = {}
    for _, guid in ipairs(LANDMARK_SLOT_GUIDS) do
        local zone = getObjectFromGUID(guid)
        if zone then
            for _, obj in ipairs(zone.getObjects()) do
                if obj.type == "Tile" or obj.type == "Card" then
                    table.insert(available, {name = obj.getName(), obj = obj})
                end
            end
        end
    end
    return available
end

local function placeLandmarkTile(tile, botSide)
    local zoneGuid = players[botSide].playZones["Landmark"]
    local zone     = getObjectFromGUID(zoneGuid)
    if not zone then msg("Could not find Landmark zone for bot.") return end

    local zonePos   = zone.getPosition()
    local zoneScale = zone.getScale()

    -- Count only acquired landmark tiles by name — the zone also contains 5 grey
    -- placeholder slot tiles which must be excluded from the slot calculation.
    local knownLandmarks = players[botSide].landmarks
    local acquiredCount  = 0
    for _, obj in ipairs(zone.getObjects()) do
        if (obj.type == "Tile" or obj.type == "Card")
            and obj ~= tile
            and knownLandmarks[obj.getName()] ~= nil
        then
            acquiredCount = acquiredCount + 1
        end
    end

    local NUM_SLOTS = 5
    local spacing   = zoneScale.x / NUM_SLOTS
    local leftEdge  = zonePos.x - zoneScale.x / 2 + spacing / 2
    local slotX     = leftEdge + acquiredCount * spacing
    tile.setPositionSmooth({slotX, zonePos.y + 0.3, zonePos.z}, false, false)
end

-- ================================================================
-- CARD EFFECT ANNOUNCEMENTS
-- ================================================================

local function advanceQuestTrack(botSide)
    players.addScore(botSide)
    msg("Quest track advanced.")
end

local function announceCardEffect(card, botSide)
    local hint = card.colorHint
    local obj  = card.obj
    local isBlue   = obj and obj.hasTag("Blue")
    local isRed    = obj and obj.hasTag("Red")
    local isGreen  = obj and obj.hasTag("Green")
    local isYellow = obj and obj.hasTag("Yellow")

    if hint == "Red" then
        msg("RED card → place all available units:")
        advisePlacement(botSide, 2)
    elseif hint == "BlueRed" then
        if isBlue then
            advanceQuestTrack(botSide)
        else
            msg("RED card → place all available units:")
            advisePlacement(botSide, 2)
        end
    elseif hint == "Blue" then
        advanceQuestTrack(botSide)
    elseif hint == "Green" then
        msg("GREEN card → bot takes a Race token.")
        msg("  2 matching symbols: reveal top 2 from pile, roll die to choose.")
        msg("  3 different symbols: reveal top from each of 3 piles, roll die to choose.")
    elseif hint == "Yellow" then
        msg("YELLOW card → bot collects coins. Bot NEVER discards a card for coins.")
    elseif hint == "Preferred" then
        if isBlue then
            advanceQuestTrack(botSide)
        elseif isRed then
            msg("RED (preferred) card → place all available units:")
            advisePlacement(botSide, 2)
        elseif isGreen then
            msg("GREEN (preferred) card → bot takes a Race token.")
            msg("  2 matching symbols: reveal top 2 from pile, roll die to choose.")
            msg("  3 different symbols: reveal top from each of 3 piles, roll die to choose.")
        elseif isYellow then
            msg("YELLOW (preferred) card → bot collects coins.")
        else
            msg("PREFERRED card — resolve per its actual color.")
        end
    else
        msg("Play: " .. card.desc .. " — resolve its effect.")
    end
end

local function announcePower(charData, botSide)
    local p = charData.power
    if p == "unit" then
        msg("Character power: place 1 unit:")
        advisePlacement(botSide, 1)
    elseif p == "move2" then
        msg("Character power: 2 Purple-card movements (follow Purple priorities).")
    elseif p == "coins3" then
        msg("Character power: gain 3 coins from supply.")
    elseif p == "coins" then
        msg("Character power: gain coins equal to card value.")
    elseif p == "unitcoins" then
        msg("Character power: place 1 unit + gain 3 coins.")
        advisePlacement(botSide, 1)
    end
end

-- ================================================================
-- PUBLIC API
-- ================================================================

-- Returns the raw DECISION_CARDS table (used by spawnSoloComponents).
function bot.getDecisionCards()
    return DECISION_CARDS
end

-- Returns a name→data map for character lookup (used by chat commands for validation).
function bot.getCharacters()
    return SOLO_CHARACTERS
end

-- Spawn 12 decision cards face-down in the bot's skill zone.
-- Must be called from within a coroutine (uses the global wait()).
function bot.spawnDeck(botSide)
    local botData  = players[botSide]
    local skillZone = getObjectFromGUID(botData.playZones["Skill"])
    if not skillZone then
        print("Bot: skill zone not found for " .. botSide)
        return
    end

    initDeckOrder()
    physCards = {}

    local pos = skillZone.getPosition()

    for stackPos, cardIdx in ipairs(soloDeck) do
        local cardData = DECISION_CARDS[cardIdx]
        local card = spawnObjectData({
            data = {
                Name     = "Card",
                Nickname = "Decision " .. cardIdx,
                GMNotes  = JSON.encode(cardData),
                Tags     = {"DecisionCard"},
                CardID   = 23000 + (cardIdx - 1),
                CustomDeck = {
                    ["230"] = {
                        FaceURL      = DECISION_FACE_URL,
                        BackURL      = DECISION_BACK_URL,
                        NumWidth     = 6,
                        NumHeight    = 2,
                        BackIsHidden = true,
                        UniqueBack   = false,
                        Type         = 0,
                    }
                },
                Transform = {
                    posX = pos.x, posY = pos.y + 0.5 + stackPos * 0.12, posZ = pos.z,
                    rotX = 0, rotY = 0, rotZ = 180,
                    scaleX = 1, scaleY = 1, scaleZ = 1,
                },
            }
        })
        physCards[cardIdx] = card
        wait(0.1)
    end
end

-- Full bot turn. Call from startBotTurn() in Global.lua.
function bot.takeTurn(botSide, character, chapterCount)
    local charData = SOLO_CHARACTERS[character]
    if not charData then
        msg("Unknown character '" .. tostring(character) .. "'. Type !solo <name> to set one.")
        return true
    end

    local sideName = botSide == "Red" and "Sauron" or "Fellowship"
    msg("====== BOT TURN (" .. character .. " / " .. sideName .. ") ======")

    -- Step 1: Landmark purchase check
    local botPlayer  = players[botSide]
    local botCoins   = players.getCoinCount(botPlayer)
    local botRegions = players.getRegionsCount(botPlayer)
    local baseCost   = LANDMARK_BASE_COST[chapterCount] or 2
    local cost       = baseCost + botRegions
    local available  = getAvailableLandmarks()

    msg("Coins: " .. botCoins
        .. " | Landmark cost: " .. cost
        .. " (" .. baseCost .. " base + " .. botRegions .. " fortresses)"
        .. " | Available tiles: " .. #available)

    if botCoins >= cost and #available > 0 then
        local chosen
        if botRegions == 6 then
            -- Pick the tile that grants a fortress in the 7th region (conquer win)
            -- Any landmark gives a fortress, so just take the first available
            chosen = available[1]
            msg("LANDMARK: " .. chosen.name .. " → CONQUER VICTORY! Cost: " .. cost .. " coins. Remove " .. cost .. " coins from bot's bag.")
        else
            local roll = math.random(6)
            local pick = math.min(roll, #available)
            chosen = available[pick]
            msg("LANDMARK: Roll d6 = " .. roll .. " → " .. chosen.name .. ". Cost: " .. cost .. " coins. Remove " .. cost .. " coins from bot's bag.")
        end
        placeLandmarkTile(chosen.obj, botSide)
        msg("====== BOT TURN END — your turn ======")
        return true
    end

    -- Step 2: Draw Decision card (flips physical card)
    local decision, cardIdx = drawCard()
    if not decision then
        msg("No Decision cards available. Bot passes.")
        msg("====== BOT TURN END — your turn ======")
        return true
    end
    msg("Decision card #" .. cardIdx .. ": [" .. decision.dir .. "] " .. table.concat(decision.priority, " → "))

    -- Step 3: Pick chapter card
    local card = findBotCard(decision, charData, chapterCount)
    if not card then
        msg("No chapter cards in play. Bot passes.")
        msg("====== BOT TURN END — your turn ======")
        return true
    end
    msg("PLAY: " .. card.desc)

    -- Physically move the chapter card into the bot's matching colour zone
    if card.obj then
        placeCardInBotZone(card.obj, botSide)
    end

    -- Step 4: Announce card effect
    announceCardEffect(card, botSide)

    -- Step 5: Announce character power
    announcePower(charData, botSide)

    -- Step 6: Repeat turn check (announce only — type !bot to trigger the next turn)
    if charData.repeatSym and decision.repeat_ == charData.repeatSym then
        msg("REPEAT TURN — execute the above, then type !bot to trigger the next bot turn.")
        return false
    end

    msg("====== BOT TURN END — your turn ======")
    return true
end

-- Serialise state for onSave().
function bot.getState()
    local guids = {}
    for idx, obj in pairs(physCards) do
        if obj and not obj.isDestroyed() then
            guids[tostring(idx)] = obj.getGUID()
        end
    end
    return {
        guids    = guids,
        deck     = soloDeck,
        discard  = soloDiscard,
    }
end

-- Restore state in onLoad().
function bot.restoreState(saved)
    if not saved then return end
    physCards   = {}
    soloDeck    = saved.deck    or {}
    soloDiscard = saved.discard or {}
    if saved.guids then
        for idx, guid in pairs(saved.guids) do
            local obj = getObjectFromGUID(guid)
            if obj then physCards[tonumber(idx)] = obj end
        end
    end
end

return bot
