-- Solo bot logic (Solo Variant 1.3 by Tommaso_Martinoli)
-- Physical: moves the selected chapter card automatically. Unit/quest/coin effects announced in chat.

local bot = {}
local players   = require("players")
local alliances = require("alliances")

local botTokenCount          = 0    -- race tokens the bot has physically placed
local botMatchedRaces        = {}   -- races where "2 matching" bonus already triggered
local botThreeDifferentDone  = false  -- "3 different" bonus is once per game

-- ================================================================
-- DATA
-- ================================================================

local SOLO_CHARACTERS = {
    ["Witch-King"]   = { power = "unit",      repeatSyms = {"alien"},        preferred = {"Red"} },
    ["Galadriel"]    = { power = "unit",      repeatSyms = {"ring"},        preferred = {"Red"} },
    ["Tom Bombadil"] = { power = "coins3",    repeatSyms = {"alien"},              preferred = {} },
    ["Saruman"]      = { power = "move2",     repeatSyms = {"ring"},        preferred = {"Green"} },
    ["Elrond"]       = { power = "move2",     repeatSyms = {"ring"},        preferred = {"Green"} },
    ["Smaug"]        = { power = "coins",     repeatSyms = {},              preferred = {"Yellow"} },
    ["Sauron"]       = { power = "unit",      repeatSyms = {"ring", "alien"},        preferred = {"Blue"} },
    ["Gandalf"]      = { power = "unit",      repeatSyms = {"ring", "alien"}, preferred = {"Blue"} },
    ["Eowyn's Stew"] = { power = "unitcoins", repeatSyms = {"ring", "alien"},      preferred = {"Blue"} },
}

-- 12 Decision cards from PDF page 11.
-- dir "LR" = evaluate chapter cards left→right, "RL" = right→left.
-- priority = ordered list of preferred colors; "Preferred" = character's own preferred color(s).
-- repeat_ = "ring" or "alien" — triggers repeat if it matches any value in the character's repeatSyms.
local DECISION_CARDS = {
    -- 1
    { dir = "LR", priority = {"BlueGreen", "RedPurple", "Preferred"}, repeat_ = nil },
    -- 2-3
    { dir = "LR", priority = {"BlueGreen", "RedPurple", "Preferred"}, repeat_ = nil },
    { dir = "LR", priority = {"BlueGreen", "RedPurple", "Preferred"}, repeat_ = nil },

    -- 4-5
    { dir = "LR", priority = {"BlueRed", "Green", "Preferred"}, repeat_ = nil },
    { dir = "LR", priority = {"BlueRed", "Green", "Preferred"}, repeat_ = nil },

    -- 6  (repeat)
    { dir = "LR", priority = {"Preferred", "BlueRed", "Green"}, repeat_ = "alien" },

    -- 7
    { dir = "RL", priority = {"BlueRed", "Green", "Preferred"}, repeat_ = nil },
    -- 8-9
    { dir = "RL", priority = {"BlueRed", "Green", "Preferred"}, repeat_ = nil },
    { dir = "RL", priority = {"BlueRed", "Green", "Preferred"}, repeat_ = nil },

    -- 10-11
    { dir = "RL", priority = {"BlueGreen", "RedPurple", "Preferred"}, repeat_ = nil },
    { dir = "RL", priority = {"BlueGreen", "RedPurple", "Preferred"}, repeat_ = nil },

    -- 12  (repeat)
    { dir = "RL", priority = {"Preferred", "BlueGreen", "RedPurple"}, repeat_ = "ring" },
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

local soloDiscardObjs = {}  -- TTS Card objects drawn this cycle (face-up at revealPos)
local deckPos         = nil -- world position of the face-down deck pile
local revealPos       = nil -- world position where the drawn card is shown

-- ================================================================
-- INTERNAL HELPERS
-- ================================================================

local function msg(text)
    broadcastToAll("[BOT] " .. text, {r = 0.7, g = 0.5, b = 1.0})
end

-- ================================================================
-- PHYSICAL DECK MANAGEMENT
-- ================================================================

-- Find the face-down decision Deck (or last remaining Card) near deckPos.
-- Uses rotation (rotZ > 90 ≈ face-down) so it ignores any face-up discard pile nearby.
local function findPhysDeck()
    if not deckPos then return nil end
    for _, obj in ipairs(getAllObjects()) do
        if obj.type == "Deck" or obj.type == "Card" then
            local pos = obj.getPosition()
            if math.abs(pos.x - deckPos.x) + math.abs(pos.z - deckPos.z) < 4 then
                if obj.getRotation().z > 90 then
                    return obj
                end
            end
        end
    end
    return nil
end

-- Find the face-up discard pile (Card or Deck) near revealPos.
-- Cards auto-stack in TTS so this may be a Deck after 2+ draws.
local function findPhysDiscard()
    if not revealPos then return nil end
    for _, obj in ipairs(getAllObjects()) do
        if obj.type == "Deck" or obj.type == "Card" then
            local pos = obj.getPosition()
            if math.abs(pos.x - revealPos.x) + math.abs(pos.z - revealPos.z) < 4 then
                if obj.getRotation().z <= 90 then
                    return obj
                end
            end
        end
    end
    return nil
end

-- Look up decision card data from the GMNotes field set at spawn time.
local function getDecisionFromCard(card)
    local idx = tonumber(card.getGMNotes())
    if idx and idx >= 1 and idx <= #DECISION_CARDS then
        return DECISION_CARDS[idx], idx
    end
    return nil, nil
end

-- Draw the next decision card and call callback(cardData, cardIdx) when ready.
-- If the deck is empty, reshuffles the discard pile first (same turn, ~3s delay).
local function drawCard(callback)
    local deck = findPhysDeck()

    if not deck then
        -- Cards auto-stack at revealPos into a Deck, destroying individual Card refs.
        -- Find the actual physical discard pile rather than relying on soloDiscardObjs.
        local discard = findPhysDiscard()
        if not discard then callback(nil, nil); return end
        msg("Decision deck empty — reshuffling.")
        discard.flip()
        discard.setPositionSmooth({deckPos.x, deckPos.y + 0.3, deckPos.z}, false, false)
        soloDiscardObjs = {}
        -- Wait until the flipped pile appears at deckPos as a Deck, then shuffle and draw.
        -- Single-card discard never forms a Deck — timeout fallback handles that case.
        Wait.condition(
            function()
                local d = findPhysDeck()
                if d and d.type == "Deck" then d.shuffle() end
                Wait.time(function() drawCard(callback) end, 1.0)
            end,
            function()
                local d = findPhysDeck()
                return d ~= nil and d.type == "Deck"
            end,
            6.0,
            function() drawCard(callback) end
        )
        return
    end

    local card
    if deck.type == "Deck" then
        card = deck.takeObject({
            position = {revealPos.x, revealPos.y + 1, revealPos.z},
            flip = true,
        })
    else
        -- Last card: it's already a standalone Card, just move and flip it
        card = deck
        card.setPositionSmooth({revealPos.x, revealPos.y + 1, revealPos.z}, false, false)
        Wait.time(function()
            if card and not card.isDestroyed() and card.is_face_down then card.flip() end
        end, 0.6)
    end

    if not card then callback(nil, nil); return end
    table.insert(soloDiscardObjs, card)
    callback(getDecisionFromCard(card))
end

-- ================================================================
-- CHAPTER CARD SELECTION
-- ================================================================

-- Flip any face-down cards in the chapter zone that are no longer covered
-- (no card remains at z-3 within horizontal reach). Called after the bot takes a card.
local function flipUncoveredCards()
    local zone = getObjectFromGUID(CHAPTER_ZONE_GUID)
    if not zone then return end
    local all, faceDownCards = {}, {}
    for _, obj in ipairs(zone.getObjects()) do
        if obj.type == "Card" then
            local pos = obj.getPosition()
            table.insert(all, {x = pos.x, z = pos.z})
            if obj.is_face_down then
                table.insert(faceDownCards, {obj = obj, x = pos.x, z = pos.z})
            end
        end
    end
    for _, fd in ipairs(faceDownCards) do
        local stillCovered = false
        for _, c in ipairs(all) do
            if math.abs(c.z - (fd.z - 3)) < 0.5 and math.abs(c.x - fd.x) < 2.4 then
                stillCovered = true
                break
            end
        end
        if not stillCovered then fd.obj.flip() end
    end
end

local function getChapterCards()
    local zone = getObjectFromGUID(CHAPTER_ZONE_GUID)
    if not zone then return {} end

    local all, faceUp = {}, {}
    for _, obj in ipairs(zone.getObjects()) do
        if obj.type == "Card" then
            local pos = obj.getPosition()
            table.insert(all, {x = pos.x, z = pos.z})
            if not obj.is_face_down then
                table.insert(faceUp, {obj = obj, x = pos.x, z = pos.z, name = obj.getName()})
            end
        end
    end

    local available = {}
    for _, card in ipairs(faceUp) do
        local covered = false
        for _, c in ipairs(all) do
            -- Covered by any card (face-up OR face-down) in the adjacent row toward the
            -- base (3 Z-units more negative) within half the column spacing (2.3 units).
            if math.abs(c.z - (card.z - 3)) < 0.5 and math.abs(c.x - card.x) < 2.4 then
                covered = true
                break
            end
        end
        if not covered then
            table.insert(available, card)
        end
    end

    table.sort(available, function(a, b) return a.x < b.x end)
    return available
end

local function cardMatchesPriority(obj, priorityColor, preferred)
    if priorityColor == "Preferred" then
        for _, pc in ipairs(preferred) do
            if obj.hasTag(pc) then return true end
        end
        return false
    elseif priorityColor == "BlueRed" then
        return obj.hasTag("Blue") or obj.hasTag("Red")
    elseif priorityColor == "BlueGreen" then
        return obj.hasTag("Blue") or obj.hasTag("Green")
    elseif priorityColor == "RedPurple" then
        return obj.hasTag("Red") or obj.hasTag("Purple")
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

local CARD_COLOUR_TAGS    = {"Red", "Blue", "Green", "Yellow", "Purple", "Skill"}
local CARD_TABLEAU_OFFSET = 1.5  -- Z units between successive cards in the same colour column
local CARD_TABLEAU_START  = 8.0  -- Z shift to anchor first card near top of zone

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

    -- Count cards of this colour already in the zone to determine the next slot
    local slotIndex = 0
    for _, existing in ipairs(zone.getObjects()) do
        if existing.type == "Card" and existing.hasTag(zoneKey) then
            slotIndex = slotIndex + 1
        end
    end
    target[3] = target[3] + CARD_TABLEAU_START - slotIndex * CARD_TABLEAU_OFFSET

    obj.setPositionSmooth(target, false, false)
    msg("Placed " .. (obj.getName() ~= "" and obj.getName() or "card") .. " in " .. zoneKey .. " zone (slot " .. slotIndex .. ").")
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

local YELLOW_COIN_VALUES = {
    ["397f1a"] = 2,
    ["3e8e79"] = 2,
    ["3b2db8"] = 2,
    ["c12035"] = 2,
    ["eb9a35"] = 4,
    ["c8fb40"] = 3,
    ["ddaa13"] = 5,
    ["ed3653"] = 5,
}

local function getYellowCoinValue(obj)
    if not obj then return 0 end
    return YELLOW_COIN_VALUES[obj.getGUID()] or 0
end

local function takeRaceToken(race, destPos)
    local raceData = alliances[race]
    if not raceData or not raceData.pos then return end
    local px, pz = raceData.pos[1], raceData.pos[3]
    local best, bestY = nil, -math.huge
    for _, obj in ipairs(getAllObjects()) do
        if obj.memo == "Alliance" then
            local p = obj.getPosition()
            local dx, dz = p.x - px, p.z - pz
            if dx*dx + dz*dz < 4 then
                if p.y > bestY then bestY = p.y; best = obj end
            end
        end
    end
    if best then
        best.setPositionSmooth(destPos, false, false)
        best.setRotationSmooth({0, 180, 180}, false, false)
    else
        msg("  (no " .. race .. " token found on table)")
    end
end

local function getBotRaceCounts(botSide)
    local zone   = getObjectFromGUID(players[botSide].playZones["Green"])
    local counts = {}
    if not zone then return counts end
    for _, obj in ipairs(zone.getObjects()) do
        if obj.type == "Card" then
            local race = alliances.getAlliance(obj.getGMNotes())
            if race then counts[race] = (counts[race] or 0) + 1 end
        end
    end
    return counts
end

local function resolveGreenCard(obj, botSide)
    local newRace = alliances.getAlliance(obj.getGMNotes())
    if not newRace then
        msg("GREEN card → no race data found (check GMNotes).")
        return
    end

    -- card is still in flight (setPositionSmooth is async), so add it manually
    local counts = getBotRaceCounts(botSide)
    counts[newRace] = (counts[newRace] or 0) + 1

    local distinct     = {}
    local newMatchRace = nil
    for race, n in pairs(counts) do
        table.insert(distinct, race)
        if n >= 2 and not botMatchedRaces[race] then newMatchRace = race end
    end

    -- Destination: left column on bot board (shield/token slots)
    local lz   = getObjectFromGUID(players[botSide].playZones["Landmark"])
    local lp   = lz and lz.getPosition() or {x=0, y=1.7, z=0}
    local dest = {lp.x - 15.15, lp.y + 0.3, lp.z - 4.9 - botTokenCount * 2.5}

    local chosenRace
    if newMatchRace then
        chosenRace = newMatchRace
        botMatchedRaces[newMatchRace] = true
        msg("GREEN card → 2 matching " .. newMatchRace .. " symbols.")
        msg("  Reveal top 2 tokens → die roll → bot takes " .. chosenRace .. " token.")
    elseif #distinct >= 3 and not botThreeDifferentDone then
        chosenRace = distinct[math.random(#distinct)]
        botThreeDifferentDone = true
        msg("GREEN card → 3 different races (" .. table.concat(distinct, ", ") .. ").")
        msg("  Reveal top token from each pile → die roll → bot takes " .. chosenRace .. " token.")
    else
        msg("GREEN card → " .. newRace .. " placed (no token yet — need 2 matching or 3 different).")
        return
    end

    takeRaceToken(chosenRace, dest)
    players.addAlliance(players[botSide], chosenRace)
    botTokenCount = botTokenCount + 1
end

function bot.debugTakeToken(botSide)
    local side = botSide or Global.getVar("game") and Global.getTable("game").botSide or "Red"
    local lz   = getObjectFromGUID(players[side].playZones["Landmark"])
    local lp   = lz and lz.getPosition() or {x=0, y=1.7, z=0}
    local dest = {lp.x - 15.15, lp.y + 0.3, lp.z - 4.9 - botTokenCount * 2.5}
    takeRaceToken("Elves", dest)
    botTokenCount = botTokenCount + 1
    msg("DEBUG: placed Elves token (slot " .. (botTokenCount - 1) .. ")")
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
        resolveGreenCard(obj, botSide)
    elseif hint == "Yellow" then
        local coinVal = getYellowCoinValue(obj)
        if coinVal > 0 then
            players.addCoins(players[botSide], coinVal)
            msg("YELLOW card → bot takes " .. coinVal .. " coin(s) from supply.")
        else
            msg("YELLOW card → bot collects coins.")
        end
    elseif hint == "Preferred" then
        if isBlue then
            advanceQuestTrack(botSide)
        elseif isRed then
            msg("RED (preferred) card → place all available units:")
            advisePlacement(botSide, 2)
        elseif isGreen then
            resolveGreenCard(obj, botSide)
        elseif isYellow then
            local coinVal = getYellowCoinValue(obj)
            if coinVal > 0 then
                players.addCoins(players[botSide], coinVal)
                msg("YELLOW (preferred) card → bot takes " .. coinVal .. " coin(s) from supply.")
            else
                msg("YELLOW (preferred) card → bot collects coins (set GMNotes on card to automate).")
            end
        else
            msg("PREFERRED card — resolve per its actual color.")
        end
    else
        -- Fallback: card was picked with no color priority match — derive effect from its actual tags.
        if isYellow then
            local coinVal = getYellowCoinValue(obj)
            if coinVal > 0 then
                players.addCoins(players[botSide], coinVal)
                msg("YELLOW card → bot takes " .. coinVal .. " coin(s) from supply.")
            else
                msg("YELLOW card → bot collects coins.")
            end
        elseif isBlue then
            advanceQuestTrack(botSide)
        elseif isRed then
            msg("RED card → place all available units:")
            advisePlacement(botSide, 2)
        elseif isGreen then
            resolveGreenCard(obj, botSide)
        else
            msg("Play: " .. card.desc .. " — resolve its effect.")
        end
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

-- Spawn 12 decision cards face-down above the bot's landmark zone.
-- TTS auto-stacks them into a Deck; we shuffle it once it settles.
-- Must be called from within a coroutine (uses the global wait()).
function bot.spawnDeck(botSide)
    botTokenCount         = 0
    botMatchedRaces       = {}
    botThreeDifferentDone = false
    local botData      = players[botSide]
    local landmarkZone = getObjectFromGUID(botData.playZones["Landmark"])
    if not landmarkZone then
        print("Bot: landmark zone not found for " .. botSide)
        return
    end

    soloDiscardObjs = {}

    local lp  = landmarkZone.getPosition()
    deckPos   = {x = lp.x - 4,   y = lp.y, z = lp.z + 6}
    revealPos = {x = lp.x + 4.5, y = lp.y, z = lp.z + 6}

    local cardGUID = Global.getVar("botCharacterCardGUID")
    if cardGUID then
        local charCard = getObjectFromGUID(cardGUID)
        if charCard then
            charCard.setPositionSmooth({deckPos.x - 7, deckPos.y, deckPos.z}, false, false)
            charCard.setRotationSmooth({0, 180, 0}, false, false)
        end
        Global.setVar("botCharacterCardGUID", nil)
    end

    for i = 1, 12 do
        spawnObjectData({
            data = {
                Name     = "Card",
                Nickname = "Decision #" .. i,
                GMNotes  = tostring(i),
                CardID = 23000 + (i - 1),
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
                    posX = deckPos.x, posY = deckPos.y + 0.5 + i * 0.08, posZ = deckPos.z,
                    rotX = 0, rotY = 90, rotZ = 180,
                    scaleX = 2.25, scaleY = 1, scaleZ = 2.25,
                },
            },
        })
        wait(0.1)
    end

    -- Wait for TTS to auto-stack cards into a Deck, then shuffle it
    wait(2)
    local deck = findPhysDeck()
    if deck and deck.type == "Deck" then
        deck.shuffle()
    end

end

-- Full bot turn. Call from startBotTurn() in Global.lua.
function bot.takeTurn(botSide, character, chapterCount, skipRepeat)
    local charData = SOLO_CHARACTERS[character]
    if not charData then
        msg("Unknown character '" .. tostring(character) .. "'. Type !solo <name> to set one.")
        return true
    end

    local sideName = botSide == "Red" and "Sauron" or "Fellowship"
    msg("====== BOT TURN (" .. character .. " / " .. sideName .. ") ======")

    -- Flip any cards the player uncovered on their turn before evaluating options.
    flipUncoveredCards()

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
            chosen = available[1]
            msg("LANDMARK: " .. chosen.name .. " → CONQUER VICTORY! Cost: " .. cost .. " coins.")
        else
            local roll = math.random(6)
            local pick = math.min(roll, #available)
            chosen = available[pick]
            msg("LANDMARK: Roll d6 = " .. roll .. " → " .. chosen.name .. ". Cost: " .. cost .. " coins.")
        end
        placeLandmarkTile(chosen.obj, botSide)
        players.removeCoins(botPlayer, cost)
        msg("====== BOT TURN END — your turn ======")
        Wait.time(botEndTurn, 1.0)
        return true
    end

    -- Step 2: Draw Decision card — handles reshuffle transparently if deck is empty
    drawCard(function(decision, cardIdx)
        if not decision then
            msg("No Decision cards available. Bot passes.")
            msg("====== BOT TURN END — your turn ======")
            botEndTurn()
            return
        end
        msg("Decision card #" .. cardIdx .. ": [" .. decision.dir .. "] " .. table.concat(decision.priority, " → "))

        -- Pause so the card flip is visible before the chapter card action
        Wait.time(function()
            -- Step 3: Pick chapter card
            local card = findBotCard(decision, charData, chapterCount)
            if not card then
                msg("No chapter cards in play. Bot passes.")
                msg("====== BOT TURN END — your turn ======")
                botEndTurn()
                return
            end
            msg("PLAY: " .. card.desc)
            if card.obj then
                placeCardInBotZone(card.obj, botSide)
                Wait.time(flipUncoveredCards, 0.8)
            end
            announceCardEffect(card, botSide)
            announcePower(charData, botSide)
            local repeatMatch = false
            if not skipRepeat and charData.repeatSyms then
                for _, sym in ipairs(charData.repeatSyms) do
                    if decision.repeat_ == sym then repeatMatch = true; break end
                end
            end
            if repeatMatch then
                msg("REPEAT TURN — bot takes another turn automatically.")
                Wait.time(function()
                    bot.takeTurn(botSide, character, chapterCount, true)
                end, 2)
                return
            end
            msg("====== BOT TURN END — your turn ======")
            botEndTurn()
        end, 1.5)
    end)

    return true
end

-- Serialise state for onSave().
function bot.getState()
    local discardGuids = {}
    for _, obj in ipairs(soloDiscardObjs) do
        if obj and not obj.isDestroyed() then
            table.insert(discardGuids, obj.getGUID())
        end
    end
    return {
        discardGuids = discardGuids,
        deckPos      = deckPos,
        revealPos    = revealPos,
    }
end

-- Restore state in onLoad().
function bot.restoreState(saved)
    if not saved then return end
    soloDiscardObjs = {}
    deckPos         = saved.deckPos   or deckPos
    revealPos       = saved.revealPos or revealPos
    if saved.discardGuids then
        for _, guid in ipairs(saved.discardGuids) do
            local obj = getObjectFromGUID(guid)
            if obj then table.insert(soloDiscardObjs, obj) end
        end
    end
end

return bot
