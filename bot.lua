-- Solo bot logic (Solo Variant 1.3 by Tommaso_Martinoli)
-- Physical: moves the selected chapter card automatically. Unit/quest/coin effects announced in chat.

local bot = {}
local players   = require("players")
local alliances = require("alliances")

local botTokenCount          = 0    -- race tokens the bot has physically placed
local botMatchedRaces        = {}   -- races where "2 matching" bonus already triggered
local botThreeDifferentDone  = false  -- "3 different" bonus is once per game
local questExtraTurn         = false  -- set when score 9 is reached; cleared in takeTurn
local botHeldEffects         = {}   -- {[effectKey]=true} for all held alliance token effects
local tokenExtraTurn         = false  -- set by Ents_NoRepeat on claim; grants extra turn
local currentCharacter       = nil   -- name of active character; set at start of takeTurn
local movedUnitGuids         = {}   -- GUIDs of units moved this turn; prevents double-move from smooth physics lag
local unitsPendingInRegion   = {}   -- region → count of units sent there this turn (for correct X offset)
local lastRedTarget          = nil  -- region chosen by the red card this turn; character power "+1 unit" reuses it

-- ================================================================
-- DATA
-- ================================================================

-- powerColor:  card color that triggers the main power (nil = every card)
-- powerEffect: "extraUnit" | "purpleMove2" | "coins3" | "quest1"
-- chainEffect: extra effect when the decision card has a repeat symbol (same effect keys)
-- preferred:   list of preferred card colors for card selection (can be multiple)
-- repeatSyms:  decision card symbols that trigger a repeat turn
local SOLO_CHARACTERS = {
    ["Witch-King"]   = { powerColor = "Red",    powerEffect = "extraUnit",   repeatSyms = {"alien"},         preferred = {"RedPurple"} },
    ["Galadriel"]    = { powerColor = "Red",    powerEffect = "extraUnit",   repeatSyms = {"ring"},          preferred = {"RedPurple"}, prefixColor = "Purple" },
    ["Tom Bombadil"] = { powerColor = nil,      powerEffect = nil,  chainEffect = "coins3", repeatSyms = {"alien"},         preferred = {} },
    ["Saruman"]      = { powerColor = "Green",  powerEffect = "purpleMove2", repeatSyms = {"ring"},          preferred = {"Green"} },
    ["Elrond"]       = { powerColor = "Green",  powerEffect = "purpleMove2", repeatSyms = {"ring"},          preferred = {"Green"} },
    ["Smaug"]        = { powerColor = "Yellow", powerEffect = "quest1",      repeatSyms = {},                preferred = {"Yellow"} },
    ["Sauron"]       = { powerColor = "Blue",   powerEffect = "extraUnit",   repeatSyms = {"ring", "alien"}, preferred = {"Blue"} },
    ["Gandalf"]      = { powerColor = "Blue",   powerEffect = "extraUnit",   repeatSyms = {"ring", "alien"}, preferred = {"Blue"} },
    ["Eowyn's Stew"] = { powerColor = "Red",    powerEffect = "extraUnit",   chainEffect = "coins3", repeatSyms = {"ring", "alien"}, preferred = {"Blue"} },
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
    { dir = "LR", priority = {"BlueRedPurple", "Green", "Preferred"}, repeat_ = nil },
    { dir = "LR", priority = {"BlueRedPurple", "Green", "Preferred"}, repeat_ = nil },

    -- 6  (repeat)
    { dir = "LR", priority = {"Preferred", "BlueRedPurple", "Green"}, repeat_ = "alien" },

    -- 7
    { dir = "RL", priority = {"BlueRedPurple", "Green", "Preferred"}, repeat_ = nil },
    -- 8-9
    { dir = "RL", priority = {"BlueRedPurple", "Green", "Preferred"}, repeat_ = nil },
    { dir = "RL", priority = {"BlueRedPurple", "Green", "Preferred"}, repeat_ = nil },

    -- 10-11
    { dir = "RL", priority = {"BlueGreen", "RedPurple", "Preferred"}, repeat_ = nil },
    { dir = "RL", priority = {"BlueGreen", "RedPurple", "Preferred"}, repeat_ = nil },

    -- 12  (repeat)
    { dir = "RL", priority = {"Preferred", "BlueGreen", "RedPurple"}, repeat_ = "ring" },
}

local LANDMARK_SLOT_GUIDS = {"cccc28", "16ed95", "25ca85"}
local LANDMARK_BASE_COST  = {7, 5, 2}

-- Maps landmark tile GUID → effect data (all fields optional)
-- region:    fortress placed here; units/quest apply to same region
-- coins:     coins gained from reserve
-- move:      number of advisory board movements
-- raceToken: true → advisory to take top 2 tokens of any Race, keep 1
-- note:      free-text advisory for effects that can't be automated
local LANDMARK_DATA = {
    ["5a0dd4"] = { name = "Barad-Dûr",    region = "Mordor",    baradDur = true },
    ["b6f393"] = { name = "Bree",         region = "Arnor",     units = 2, move = 2 },
    ["998a13"] = { name = "Erebor",       region = "Rhovanion", coins = 5, move = 1 },
    ["159945"] = { name = "Grey Havens",  region = "Lindon",    raceToken = true },
    ["f9dae8"] = { name = "Helm's Deep",  region = "Rohan",     units = 3 },
    ["f07c41"] = { name = "Isengard",     region = "Enedwaith", quest = 1, note = "discard your grey card from the skill with fewest icons (tie: highest chapter; prefer chaining symbol)" },
    ["c48847"] = { name = "Minas Tirith", region = "Gondor",    units = 1, quest = 2 },
    ["87f456"] = { name = "Grond",        grond = true },
    ["b645f6"] = { name = "The Shire",    shire = true },
}

local REGION_ZONE_GUIDS = {"e80bf4", "449256", "80d93f", "9e8841", "c78a97", "99fa90", "33798b"}
local REGION_NAMES = {
    ["e80bf4"] = "Arnor",      ["449256"] = "Gondor",    ["80d93f"] = "Rohan",
    ["9e8841"] = "Lindon",     ["c78a97"] = "Rhovanion", ["99fa90"] = "Enedwaith",
    ["33798b"] = "Mordor",
}
local REGION_BY_NAME = {}
for guid, name in pairs(REGION_NAMES) do REGION_BY_NAME[name] = guid end

local REGION_HEX = {
    Arnor     = "9B9B9B",
    Gondor    = "4A90D9",
    Rohan     = "5DBB63",
    Lindon    = "00B4CC",
    Rhovanion = "A8D44D",
    Enedwaith = "8B3A62",
    Mordor    = "CC3333",
}
local function rc(name)
    local hex = REGION_HEX[name]
    return hex and ("[" .. hex .. "]" .. name .. "[-]") or name
end

local REGION_FORTRESS_POS = {
    Arnor     = {x = -2.73, y = 2.57, z = 11.36},
    Gondor    = {x = -0.80, y = 2.50, z =  3.62},
    Rohan     = {x =  1.20, y = 2.50, z =  6.60},
    Lindon    = {x = -7.40, y = 2.57, z = 10.41},
    Rhovanion = {x =  3.51, y = 2.57, z = 10.33},
    Enedwaith = {x = -3.51, y = 2.57, z =  7.01},
    Mordor    = {x =  4.92, y = 2.50, z =  3.98},
}

local REGION_ADJ = {
    Rhovanion = {"Mordor", "Rohan", "Arnor"},
    Mordor    = {"Rhovanion", "Gondor", "Rohan"},
    Rohan     = {"Rhovanion", "Mordor", "Gondor", "Enedwaith", "Arnor"},
    Gondor    = {"Mordor", "Rohan", "Enedwaith"},
    Arnor     = {"Rhovanion", "Rohan", "Enedwaith", "Lindon"},
    Enedwaith = {"Rohan", "Gondor", "Arnor", "Lindon"},
    Lindon    = {"Arnor", "Enedwaith"},
}

-- Maps purple chapter card GUID → {coins=N, unitRemove=N, move=N}
local PURPLE_CARD_DATA = {
    ["e20359"] = { coins = 1, unitRemove = 2, move = 0 },
    ["09d68f"] = { coins = 0, unitRemove = 0, move = 3 },
    ["1aa233"] = { coins = 0, unitRemove = 1, move = 2 },
    ["5b95ab"] = { coins = 2, unitRemove = 1, move = 0 },
    ["53abd8"] = { coins = 1, unitRemove = 1, move = 1 },
    ["8988e1"] = { coins = 1, unitRemove = 0, move = 2 },
}

-- Maps alliance token GUID → effect key
local ALLIANCE_TOKEN_DATA = {
    -- Elves
    ["1cb208"] = "Elves_NoRepeatYellow",    -- Take an extra turn when bot plays a yellow card. No extra turn when playing Yellow card IF current decision card already has a repeat turn symbol equal to its character card
    ["00ad0e"] = "Elves_RedCard",           -- When bot plays a Red card: follow red card instructions.
    ["e5f4d5"] = "Elves_IgnoreSkills",      -- bot always ignore Skills

    -- Dwarves
    ["072751"] = "Dwarves_NoCost",           -- Landmark: When bot claims landmark, removes additional cost based on number of fortress pawns, but not the base cost of 7, 5, 2 depending on current chapter.
    ["bba2cf"] = "Dwarves_NoRepeatLandmark", -- When bot plays Landmark, take an extra turn. No extra turn IF current decision card already has a repeat turn symbol equal to the landmark's name
    ["e7fc3b"] = "Dwarves_PurpleMovement",   -- When bot plays a green card, complete 2 movements. follow Purple cards for movement

    -- Hobbits
    ["3713be"] = "Hobbits_Eagle",            -- Eagle counts as a Race symbol for 1 of the 6 Race symbols for races victory.
    ["aecd5d"] = "Hobbits_RedUnits",         -- When bot plays a Blue card, place 1 unit in any region.
    ["7335ef"] = "Hobbits_Coins",            -- +3 coins when this token is claimed

    -- Humans
    ["e3370d"] = "Humans_QuestYellow",       -- When bot plays a Yellow card: quest track +1
    ["e786d8"] = "Humans_ExtraUnit",         -- When bot plays Red card: place 1 additional unit
    ["a4b3b5"] = "Humans_NoSell",            -- The bot never discards card for coins

    -- Ents
    ["1bb39e"] = "Ents_NoRepeat",            -- Take another turn after finishing this one. No extra turn if the current decision card already has a repeat turn symbol equal to the token's name
    ["6e2f4c"] = "Ents_FortDestroy",         -- Remove player Fortress (fewest units region), roll to break tieshwow
    ["8b5942"] = "Ents_TripleManeuver",      -- Roll die 3 times for Purple card effects

    -- Wizards
    ["1e9429"] = "Wizards_Quest2",           -- Quest track +2 when token claimed
    ["1423e6"] = "Wizards_DoubleUnits",      -- Follow Red cards for BOTH unit placements
    ["f1db3c"] = "Wizards_PlayDiscard",      -- Reveal Decision card, play from Chapter discard (advisory)
}

local RACE_TOKEN_GUIDS = {
    Elves   = {"1cb208", "00ad0e", "e5f4d5"},
    Dwarves = {"072751", "bba2cf", "e7fc3b"},
    Hobbits = {"3713be", "aecd5d", "7335ef"},
    Humans  = {"e3370d", "e786d8", "a4b3b5"},
    Ents    = {"1bb39e", "6e2f4c", "8b5942"},
    Wizards = {"1e9429", "1423e6", "f1db3c"},
}

-- GUIDs of all chapter cards (any colour) that have a chaining symbol
local CHAIN_CARD_GUIDS = {
    ["73d9a8"] = true,
    ["a38bbc"] = true,
    ["39e1b9"] = true,
    ["346e4c"] = true,
    ["a4d2d7"] = true,
    ["7c9613"] = true,
    ["29dabc"] = true,
    ["1da78b"] = true,
    ["4b57fd"] = true,
    ["f8ea86"] = true,
    ["b03533"] = true,
    ["7eb709"] = true,
    ["4b57fd"] = true,
    ["4b57fd"] = true,
    ["4b57fd"] = true,
    ["4b57fd"] = true
}

-- Maps red chapter card GUID → {regions = {name1, name2}, units = N}
local RED_CARD_DATA = {
    ["f8ea86"] = { regions = {"Gondor", "Rohan"}, units = 1 },
    ["a38bbc"] = { regions = {"Enedwaith", "Rhovanion"}, units = 1 },
    ["39e1b9"] = { regions = {"Lindon", "Arnor"}, units = 1 },
    ["10dced"] = { regions = {"Enedwaith", "Rohan"}, units = 2 },  
    ["b0e256"] = { regions = {"Gondor", "Mordor"}, units = 2 },
    ["8fa50f"] = { regions = {"Lindon", "Enedwaith"}, units = 2 },
    ["162943"] = { regions = {"Lindon", "Rohan"}, units = 2 },
    ["7557ac"] = { regions = {"Arnor", "Rhovanion"}, units = 2 },
    ["293a46"] = { regions = {"Lindon", "Mordor"}, units = 3 },
    ["ad3347"] = { regions = {"Gondor", "Arnor"}, units = 3 },
    ["0da986"] = { regions = {"Rhovanion", "Gondor"}, units = 3 },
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

local CARD_COLORS = {
    Red       = {r = 1.0,  g = 0.3,  b = 0.2 },
    Yellow    = {r = 1.0,  g = 0.85, b = 0.1 },
    Green     = {r = 0.25, g = 0.85, b = 0.25},
    Blue      = {r = 0.3,  g = 0.6,  b = 1.0 },
    Purple    = {r = 0.7,  g = 0.3,  b = 1.0 },
    Placement = {r = 0.9,  g = 0.6,  b = 0.1 },  -- amber: physical pieces moved
    Play      = {r = 0.7,  g = 0.7,  b = 0.7 },  -- grey: PLAY line
    General   = {r = 1.0,  g = 1.0,  b = 1.0 },  -- white: structural/advisory
}
local currentMsgColor = nil

local PREFERRED_HEX = {
    Red    = "FF4D33",
    Yellow = "FFD91A",
    Green  = "40CC40",
    Blue   = "4D99FF",
    Purple = "B34DFF",
}
local function prefix()
    local name = currentCharacter or "BOT"
    local charData = SOLO_CHARACTERS and SOLO_CHARACTERS[name]
    local hex = charData and PREFERRED_HEX[charData.prefixColor or charData.powerColor or ""]
    if hex then
        return "[[" .. hex .. "]" .. name .. "[-]] "
    end
    return "[" .. name .. "] "
end
local function msg(text, color)
    printToAll(prefix() .. text, color or currentMsgColor or {r = 0.7, g = 0.5, b = 1.0})
end
local function broadcast(text, color)
    broadcastToAll(prefix() .. text, color or currentMsgColor or {r = 0.7, g = 0.5, b = 1.0})
end

local function hasEffect(key) return botHeldEffects[key] == true end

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

-- All face-up cards in the chapter zone (used by The Shire — ignores coverage).
-- Sorted left→right, then top→bottom within a column.
local function getAllFaceUpChapterCards()
    local zone = getObjectFromGUID(CHAPTER_ZONE_GUID)
    if not zone then return {} end
    local faceUp = {}
    for _, obj in ipairs(zone.getObjects()) do
        if obj.type == "Card" and not obj.is_face_down then
            local pos = obj.getPosition()
            table.insert(faceUp, {obj = obj, x = pos.x, z = pos.z, name = obj.getName()})
        end
    end
    table.sort(faceUp, function(a, b)
        if math.abs(a.x - b.x) > 0.5 then return a.x < b.x end
        return a.z > b.z  -- higher z = top of column
    end)
    return faceUp
end

local function cardMatchesPriority(obj, priorityColor, preferred)
    if priorityColor == "Preferred" then
        for _, pc in ipairs(preferred) do
            if obj.hasTag(pc) then return true end
        end
        return false
    end
    -- Split CamelCase compound color e.g. "BlueRedGreen" → {"Blue","Red","Green"}
    for color in priorityColor:gmatch("%u%l*") do
        if obj.hasTag(color) then return true end
    end
    return false
end

local function findBotCard(decision, charData, chapterCount, unrestricted, cards)
    cards = cards or getChapterCards()
    if #cards == 0 then return nil end

    -- Elves_IgnoreSkills: filter out any Skill-tagged cards (skipped for The Shire)
    if not unrestricted and hasEffect("Elves_IgnoreSkills") then
        local filtered = {}
        for _, c in ipairs(cards) do
            if not (c.obj and c.obj.hasTag("Skill")) then table.insert(filtered, c) end
        end
        cards = filtered
        if #cards == 0 then return nil end
    end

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
    msg("Placed " .. (obj.getName() ~= "" and obj.getName() or "card") .. " in " .. zoneKey .. " zone (slot " .. slotIndex .. ").", CARD_COLORS.Placement)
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
                local botName = players[botSide].name
                if obj.hasTag("Unit") then
                    if obj.hasTag(botName) then botU = botU + 1 else playerU = playerU + 1 end
                elseif obj.hasTag("Fortress") then
                    if obj.hasTag(botName) then botFort = true else playerFort = true end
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

local function advisePlacement(botSide, numUnits, allowedRegions)
    local regions = getRegionData(botSide)
    if allowedRegions then
        local filtered = {}
        for _, r in ipairs(regions) do
            for _, a in ipairs(allowedRegions) do
                if r.name == a then table.insert(filtered, r); break end
            end
        end
        regions = filtered
    end

    local botCount = 0
    for _, r in ipairs(regions) do
        if r.botU > 0 or r.botFort then botCount = botCount + 1 end
    end

    -- Priority 1: 7th region → Conquer Victory
    if botCount == 6 then
        for _, r in ipairs(regions) do
            if r.botU == 0 and not r.botFort then
                msg("  ↳ " .. rc(r.name) .. " → CONQUER VICTORY! (" .. numUnits .. " unit(s))")
                return r.name
            end
        end
    end
    -- Priority 2: no bot presence at all
    for _, r in ipairs(regions) do
        if r.botU == 0 and not r.botFort then
            msg("  ↳ " .. rc(r.name) .. " (no bot presence, " .. numUnits .. " unit(s))")
            return r.name
        end
    end
    -- Priority 3: contest player, no player fortress
    for _, r in ipairs(regions) do
        if r.playerU > 0 and r.playerU <= numUnits and not r.playerFort then
            msg("  ↳ " .. rc(r.name) .. " (contest — player has no fortress, " .. numUnits .. " unit(s))")
            return r.name
        end
    end
    -- Priority 4: contest player, with player fortress
    for _, r in ipairs(regions) do
        if r.playerU > 0 and r.playerU <= numUnits then
            msg("  ↳ " .. rc(r.name) .. " (contest — player has fortress, " .. numUnits .. " unit(s))")
            return r.name
        end
    end
    -- Priority 5: roll die
    if #regions == 0 then return nil end
    local roll = math.random(#regions)
    msg("  ↳ No clear target — roll die → " .. rc(regions[roll].name) .. " (" .. numUnits .. " unit(s))")
    return regions[roll].name
end

local function placeUnitsInRegion(botSide, regionName, count)
    local zoneGuid = REGION_BY_NAME[regionName]
    local zone     = zoneGuid and getObjectFromGUID(zoneGuid)
    if not zone then msg("  (zone not found for " .. rc(regionName) .. ")") return end
    local zonePos = zone.getPosition()

    local pending = unitsPendingInRegion[regionName] or 0
    local placed = 0
    for _, obj in ipairs(getAllObjects()) do
        if placed >= count then break end
        if obj.type ~= "Bag" and obj.hasTag("Unit") and obj.hasTag(players[botSide].name) then
            local guid = obj.getGUID()
            if not movedUnitGuids[guid] then
                local inRegion = false
                for _, g in ipairs(REGION_ZONE_GUIDS) do
                    local z = getObjectFromGUID(g)
                    if z then
                        for _, zo in ipairs(z.getObjects()) do
                            if zo == obj then inRegion = true; break end
                        end
                    end
                    if inRegion then break end
                end
                if not inRegion then
                    local slot = pending + placed
                    obj.setPositionSmooth({zonePos.x + slot * 0.5, zonePos.y + 0.5, zonePos.z}, false, false)
                    movedUnitGuids[guid] = true
                    placed = placed + 1
                end
            end
        end
    end
    unitsPendingInRegion[regionName] = pending + placed
    if placed == 0 then
        msg("  (no available units to place)")
    else
        msg("  → placed " .. placed .. " unit(s) in " .. rc(regionName), CARD_COLORS.Placement)
        -- Check for battle: bot units placed into a region with player units
        local regions = getRegionData(botSide)
        for _, r in ipairs(regions) do
            if r.name == regionName and r.playerU > 0 then
                msg("  ⚔ BATTLE in " .. rc(regionName) .. " — press the battle button!", CARD_COLORS.General)
                break
            end
        end
    end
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

local function returnFortressToSupply(obj, oppName, oppSide)
    for _, fo in ipairs(getAllObjects()) do
        if fo ~= obj and fo.hasTag("Fortress") and fo.hasTag(oppName) then
            local inRegion = false
            for _, g in ipairs(REGION_ZONE_GUIDS) do
                local z = getObjectFromGUID(g)
                if z then for _, zo in ipairs(z.getObjects()) do
                    if zo == fo then inRegion = true; break end
                end end
                if inRegion then break end
            end
            if not inRegion then
                local fp = fo.getPosition()
                obj.setPositionSmooth({fp.x + 0.6, fp.y, fp.z}, false, false)
                return
            end
        end
    end
    local lz = getObjectFromGUID(players[oppSide] and players[oppSide].playZones["Landmark"])
    if lz then local lp = lz.getPosition(); obj.setPositionSmooth({lp.x, lp.y + 0.5, lp.z}, false, false) end
end

local function destroyPlayerFortress(botSide)
    local oppSide = botSide == "Red" and "Yellow" or "Red"
    local oppName = players[botSide].name == "Sauron" and "Fellowship" or "Sauron"
    local regions = getRegionData(botSide)
    local candidates = {}
    for _, r in ipairs(regions) do
        if r.playerFort then table.insert(candidates, r) end
    end
    if #candidates == 0 then
        msg("  (opponent has no fortresses to remove)")
        return
    end
    table.sort(candidates, function(a, b) return a.playerU < b.playerU end)
    local target = candidates[1]
    if #candidates > 1 and candidates[2].playerU == target.playerU then
        msg("  → tie on fewest units — roll die. Candidates: " .. rc(target.name) .. " / " .. rc(candidates[2].name))
    end
    local zoneGuid = REGION_BY_NAME[target.name]
    local zone = zoneGuid and getObjectFromGUID(zoneGuid)
    if zone then
        for _, obj in ipairs(zone.getObjects()) do
            if obj.hasTag("Fortress") and obj.hasTag(oppName) then
                msg("  → returning " .. oppName .. "'s fortress from " .. rc(target.name))
                returnFortressToSupply(obj, oppName, oppSide)
                return
            end
        end
    end
    msg("  (fortress object not found in " .. rc(target.name) .. ")")
end

local function resolveGrond(botSide)
    local oppSide  = botSide == "Red" and "Yellow" or "Red"
    local regions  = getRegionData(botSide)
    local oppName  = players[botSide].name == "Sauron" and "Fellowship" or "Sauron"

    -- Find regions where player has a fortress; pick the one with most units
    local candidates = {}
    for _, r in ipairs(regions) do
        if r.playerFort then table.insert(candidates, r) end
    end
    if #candidates == 0 then
        msg("Grond: opponent has no fortresses to remove"); return
    end
    table.sort(candidates, function(a, b) return a.playerU > b.playerU end)
    local target = candidates[1]
    if #candidates > 1 and candidates[2].playerU == target.playerU then
        local names = {}
        for _, c in ipairs(candidates) do
            if c.playerU == target.playerU then table.insert(names, rc(c.name)) end
        end
        msg("Grond: tie on most units — roll die. Candidates: " .. table.concat(names, " / "))
        target = candidates[math.random(#candidates)]
    end

    -- Return fortress to player's supply (near their other unplaced fortresses)
    local zoneGuid = REGION_BY_NAME[target.name]
    local zone     = zoneGuid and getObjectFromGUID(zoneGuid)
    if zone then
        for _, obj in ipairs(zone.getObjects()) do
            if obj.hasTag("Fortress") and obj.hasTag(oppName) then
                broadcast("Grond: returning " .. oppName .. "'s fortress from " .. rc(target.name))
                returnFortressToSupply(obj, oppName, oppSide)
                break
            end
        end
    end

    -- Retreat units to an adjacent region already occupied by the player
    if target.playerU > 0 and zone then
        local retreatTo = nil
        for _, adjName in ipairs(REGION_ADJ[target.name] or {}) do
            for _, r in ipairs(regions) do
                if r.name == adjName and r.playerU > 0 then
                    retreatTo = r; break
                end
            end
            if retreatTo then break end
        end

        if retreatTo then
            local destGuid = REGION_BY_NAME[retreatTo.name]
            local destZone = destGuid and getObjectFromGUID(destGuid)
            if destZone then
                local destPos = destZone.getPosition()
                local moved = 0
                for _, obj in ipairs(zone.getObjects()) do
                    if obj.hasTag("Unit") and obj.hasTag(oppName) then
                        obj.setPositionSmooth({destPos.x + moved*0.5, destPos.y+0.5, destPos.z}, false, false)
                        moved = moved + 1
                    end
                end
                if moved > 0 then
                    msg("Grond: " .. moved .. " unit(s) retreat from " .. rc(target.name) .. " → " .. rc(retreatTo.name))
                end
            end
        else
            msg("Grond: no adjacent player region — units remain in " .. rc(target.name))
        end
    end
end

local function advanceQuestTrack(botSide)
    players.addScore(botSide)
    local score = players[botSide].score
    if score == 3 then
        players.addCoins(players[botSide], 1)
        msg("QUEST BONUS (score 3): +1 coin")
    elseif score == 6 then
        msg("QUEST BONUS (score 6): place 1 unit")
        local target = advisePlacement(botSide, 1, nil)
        if target then placeUnitsInRegion(botSide, target, 1) end
    elseif score == 9 then
        questExtraTurn = true
    elseif score == 12 then
        msg("QUEST BONUS (score 12): remove opponent's fortress")
        destroyPlayerFortress(botSide)
    end
end

local function placeFortressInRegion(botSide, regionName)
    local zoneGuid = REGION_BY_NAME[regionName]
    local zone = zoneGuid and getObjectFromGUID(zoneGuid)
    if not zone then msg("  (zone not found for " .. rc(regionName) .. ")") return end
    local zonePos = zone.getPosition()
    local botName = players[botSide].name
    for _, obj in ipairs(getAllObjects()) do
        if obj.hasTag("Fortress") and obj.hasTag(botName) then
            local inRegion = false
            for _, g in ipairs(REGION_ZONE_GUIDS) do
                local z = getObjectFromGUID(g)
                if z then
                    for _, zo in ipairs(z.getObjects()) do
                        if zo == obj then inRegion = true; break end
                    end
                end
                if inRegion then break end
            end
            if not inRegion then
                local fp = REGION_FORTRESS_POS[regionName] or {x = zonePos.x, y = zonePos.y + 0.5, z = zonePos.z}
                obj.setPositionSmooth(fp, false, false)
                players.addRegion(players[botSide], regionName)
                msg("  → fortress placed in " .. rc(regionName))
                return
            end
        end
    end
    msg("  (no available fortress to place in " .. rc(regionName) .. ")")
end

local resolvePurpleMovement  -- forward declaration; defined after resolveBlueCard
local resolveBaradDur        -- forward declaration; defined after announceCardEffect
local announceCardEffect     -- forward declaration
local applyCharacterPower    -- forward declaration
local resolveShire           -- forward declaration; defined after applyCharacterPower
local resolveGreyHavens      -- forward declaration; defined after claimAllianceToken

local function resolveLandmarkEffect(tile, botSide, charData, onDone)
    local data = LANDMARK_DATA[tile.getGUID()]
    if not data then
        msg("LANDMARK: " .. tile.getName() .. " — add GUID " .. tile.getGUID() .. " to LANDMARK_DATA")
        if onDone then onDone() end; return
    end

    if data.shire     then resolveShire(botSide, charData, onDone); return end

    if data.region    then placeFortressInRegion(botSide, data.region) end
    if data.units     then placeUnitsInRegion(botSide, data.region, data.units) end
    if data.quest then
        advanceQuestTrack(botSide)
        for i = 2, data.quest do
            local delay = (i - 1) * 0.6
            Wait.time(function() advanceQuestTrack(botSide) end, delay)
        end
    end
    if data.coins     then players.addCoins(players[botSide], data.coins); msg("  → +" .. data.coins .. " coins") end
    if data.name      then msg("LANDMARK: " .. data.name) end
    if data.baradDur  then resolveBaradDur(botSide, charData) end
    if data.grond     then resolveGrond(botSide) end
    if data.raceToken then resolveGreyHavens(botSide) end
    if data.note then
        if data.name == "Isengard" then
            local oppSide = botSide == "Red" and "Yellow" or "Red"
            local oppName = players[oppSide] and players[oppSide].name or "opponent"
            broadcastToAll("⚠ " .. oppName .. ": " .. data.note, CARD_COLORS.Red)
        else
            msg("  → " .. data.note)
        end
    end

    if data.move then
        -- Delay so freshly placed units settle in zones before movement reads region data.
        -- onDone is called after movement completes so the turn doesn't end too early.
        local moveCount = data.move
        Wait.time(function()
            resolvePurpleMovement(botSide, moveCount)
            if onDone then onDone() end
        end, 1.0)
    else
        if onDone then onDone() end
    end
end

-- ================================================================
-- CARD EFFECT ANNOUNCEMENTS
-- ================================================================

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

local BLUE_CARD_RINGS = {
    ["346e4c"] = 1,
    ["33eb63"] = 1,
    ["73d9a8"] = 1,
    ["1da78b"] = 1,
    ["609918"] = 2,
    ["a4bb79"] = 2,
    ["bc05f7"] = 1,
    ["552bb0"] = 2,
    ["1c8985"] = 3,
    ["0bc4d1"] = 2,
    ["682519"] = 2,
    ["99654f"] = 2,
    ["c34bbf"] = 2,
}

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
        return best
    else
        msg("  (no " .. race .. " token found on table)")
    end
    return nil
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

local function claimAllianceToken(tokenGuid, botSide, decision)
    if not tokenGuid then
        msg("  (no token object returned)")
        return
    end
    local effect = ALLIANCE_TOKEN_DATA[tokenGuid]
    if not effect then
        msg("  (GUID " .. tokenGuid .. " not in ALLIANCE_TOKEN_DATA — add it)", CARD_COLORS.Green)
        return
    end
    if botHeldEffects[effect] then
        msg("  (" .. effect .. " already held)", CARD_COLORS.Green)
        return
    end

    botHeldEffects[effect] = true
    msg("ALLIANCE: token → " .. effect, CARD_COLORS.Green)

    local decisionHasRepeat = decision and decision.repeat_ ~= nil

    if effect == "Hobbits_Coins" then
        if currentCharacter == "Tom Bombadil" then
            msg("  → +3 coins skipped (Tom Bombadil: coins come from chaining symbol only)", CARD_COLORS.Green)
        else
            players.addCoins(players[botSide], 3)
            msg("  → +3 coins", CARD_COLORS.Green)
        end
    elseif effect == "Wizards_Quest2" then
        advanceQuestTrack(botSide)
        Wait.time(function() advanceQuestTrack(botSide) end, 0.6)
        msg("  → quest +2", CARD_COLORS.Green)
    elseif effect == "Ents_FortDestroy" then
        destroyPlayerFortress(botSide)
    elseif effect == "Ents_NoRepeat" then
        if not decisionHasRepeat then
            tokenExtraTurn = true
            msg("  → extra turn granted (Ents token)", CARD_COLORS.Green)
        else
            msg("  → extra turn skipped: decision card already repeats (Ents token)", CARD_COLORS.Green)
        end
    elseif effect == "Wizards_PlayDiscard" then
        msg("  → advisory: reveal next Decision card; play matching card from Chapter discard pile", CARD_COLORS.Green)
    elseif effect == "Dwarves_NoRepeatLandmark" then
        msg("  → ongoing: landmark purchase will grant an extra turn (Dwarves token)", CARD_COLORS.Green)
    elseif effect == "Dwarves_PurpleMovement" then
        msg("  → ongoing: green card will also trigger 2 purple movements (Dwarves token)", CARD_COLORS.Green)
    elseif effect == "Hobbits_Eagle" then
        msg("  → ongoing: Eagle counts as a Race symbol (1 of 6 needed for Race victory)", CARD_COLORS.Green)
    elseif effect == "Humans_NoSell" then
        msg("  → ongoing: bot never discards a card for coins", CARD_COLORS.Green)
    elseif effect == "Elves_IgnoreSkills" then
        msg("  → ongoing: bot will ignore Skill cards", CARD_COLORS.Green)
    elseif effect == "Elves_NoRepeatYellow" then
        msg("  → ongoing: bot gains extra turn when playing Yellow cards", CARD_COLORS.Green)
    elseif effect == "Elves_RedCard" then
        msg("  → ongoing: bot follows red card instructions for any region", CARD_COLORS.Green)
    elseif effect == "Humans_ExtraUnit" then
        msg("  → ongoing: bot places 1 extra unit on Red cards", CARD_COLORS.Green)
    elseif effect == "Humans_QuestYellow" then
        msg("  → ongoing: Yellow cards also advance quest track +1", CARD_COLORS.Green)
    elseif effect == "Dwarves_NoCost" then
        msg("  → ongoing: landmark cost reduced (no fortress multiplier)", CARD_COLORS.Green)
    elseif effect == "Ents_TripleManeuver" then
        msg("  → ongoing: Purple card movement rolled 3 times", CARD_COLORS.Green)
    elseif effect == "Wizards_DoubleUnits" then
        msg("  → ongoing: bot follows Red card for both unit placements", CARD_COLORS.Green)
    elseif effect == "Hobbits_RedUnits" then
        msg("  → ongoing: Blue card also places 1 unit in any region", CARD_COLORS.Green)
    end
end

local function removePlayerCoins(botSide, n)
    local oppColor = (botSide == "Red") and "Yellow" or "Red"
    local oppPlayer = players[oppColor]
    if oppPlayer then
        players.removeCoins(oppPlayer, n)
        msg("  → removed " .. n .. " coin(s) from player", CARD_COLORS.Purple)
    end
end

local function removePlayerUnits(botSide, count)
    local regions = getRegionData(botSide)
    local oppColor = (botSide == "Red") and "Yellow" or "Red"
    local oppName  = players[oppColor].name

    local function adjToBotUnit(regionName)
        for _, adj in ipairs(REGION_ADJ[regionName] or {}) do
            for _, r in ipairs(regions) do
                if r.name == adj and r.botU > 0 then return true end
            end
        end
        return false
    end

    -- Build priority-ordered region list (deduplicated)
    local ordered, seen = {}, {}
    local function addIfNew(r)
        if not seen[r.name] then seen[r.name] = true; table.insert(ordered, r) end
    end
    for _, r in ipairs(regions) do if r.playerU == 1 and not r.playerFort                       then addIfNew(r) end end
    for _, r in ipairs(regions) do if r.playerU > 0  and not r.playerFort and adjToBotUnit(r.name) then addIfNew(r) end end
    for _, r in ipairs(regions) do if r.playerU == 1 and r.playerFort                           then addIfNew(r) end end
    for _, r in ipairs(regions) do if r.playerU > 0  and adjToBotUnit(r.name)                  then addIfNew(r) end end
    for _, r in ipairs(regions) do if r.playerU > 0                                             then addIfNew(r) end end

    -- Collect targets up front to avoid stale zone data on multiple removals
    local toRemove, removedGuids = {}, {}
    for _, r in ipairs(ordered) do
        if #toRemove >= count then break end
        local zone = getObjectFromGUID(REGION_BY_NAME[r.name])
        if zone then
            for _, obj in ipairs(zone.getObjects()) do
                if #toRemove >= count then break end
                if obj.hasTag("Unit") and obj.hasTag(oppName) and not removedGuids[obj.getGUID()] then
                    table.insert(toRemove, { obj = obj, region = r.name })
                    removedGuids[obj.getGUID()] = true
                end
            end
        end
    end

    if #toRemove == 0 then
        msg("  (no player units to remove)")
        if #ordered == 0 then msg("  → roll die (no priority match)") end
        return
    end

    -- Find a supply unit position to return pieces to (any same-faction unit not in a region)
    local supplyPos = nil
    for _, obj in ipairs(getAllObjects()) do
        if obj.type ~= "Bag" and obj.hasTag("Unit") and obj.hasTag(oppName) then
            local inRegion = false
            for _, g in ipairs(REGION_ZONE_GUIDS) do
                local z = getObjectFromGUID(g)
                if z then for _, zo in ipairs(z.getObjects()) do if zo == obj then inRegion = true; break end end end
                if inRegion then break end
            end
            if not inRegion then supplyPos = obj.getPosition(); break end
        end
    end

    for i, item in ipairs(toRemove) do
        local dest = supplyPos
            and { supplyPos.x + (i - 1) * 0.6, supplyPos.y, supplyPos.z }
            or  { -30 + (i - 1) * 0.6, 2, 0 }
        item.obj.setPositionSmooth(dest, false, false)
        msg("  → removed player unit from " .. rc(item.region), CARD_COLORS.Placement)
    end
end

resolvePurpleMovement = function(botSide, count)
    local botName = players[botSide].name
    -- Track committed moves so each iteration sees correct effective counts
    local pendingOut = {}  -- regionName → units leaving (not yet reflected in zone)
    local pendingIn  = {}  -- regionName → units arriving (not yet reflected in zone)

    for i = 1, count do
        local regions = getRegionData(botSide)
        -- Apply pending adjustments so each iteration sees accurate counts
        for _, r in ipairs(regions) do
            r.botU = r.botU - (pendingOut[r.name] or 0) + (pendingIn[r.name] or 0)
        end

        local botCount = 0
        for _, r in ipairs(regions) do
            if r.botU > 0 or r.botFort then botCount = botCount + 1 end
        end

        local dest = nil
        -- P1: take the 7th region to complete conquest
        if botCount >= 6 then
            for _, r in ipairs(regions) do
                if r.botU == 0 and not r.botFort then dest = r; break end
            end
        end
        -- P2: expand into a truly empty region (no player units or fortress)
        if not dest then
            for _, r in ipairs(regions) do
                if r.botU == 0 and not r.botFort and r.playerU == 0 and not r.playerFort then dest = r; break end
            end
        end
        -- P3: no bot presence, player has fortress but no units (move in alongside)
        if not dest then
            for _, r in ipairs(regions) do
                if r.botU == 0 and not r.botFort and r.playerU == 0 then dest = r; break end
            end
        end
        -- P4: no bot presence, player units present but no fortress (can displace)
        if not dest then
            for _, r in ipairs(regions) do
                if r.botU == 0 and not r.botFort and not r.playerFort then dest = r; break end
            end
        end
        -- P5: no bot presence, any (includes fortress regions)
        if not dest then
            for _, r in ipairs(regions) do
                if r.botU == 0 and not r.botFort then dest = r; break end
            end
        end
        -- P6: player units outnumbered, no fortress (attack)
        if not dest then
            for _, r in ipairs(regions) do
                if r.playerU > 0 and r.playerU <= count and not r.playerFort then dest = r; break end
            end
        end
        -- P7: player units outnumbered, with fortress
        if not dest then
            for _, r in ipairs(regions) do
                if r.playerU > 0 and r.playerU <= count then dest = r; break end
            end
        end
        -- P8: roll die
        if not dest then
            local roll = math.random(#regions)
            dest = regions[roll]
            msg("  → movement " .. i .. ": roll die → " .. rc(dest.name))
        end

        if dest then
            -- Source: units trade 1:1 in battle, so effective spendable = botU - playerU
            -- Prefer regions with no player units first; require at least 1 unit spare after battle
            local source = nil
            for _, r in ipairs(regions) do
                local avail = r.botU - r.playerU
                if avail > 1 and r.playerU == 0 then
                    if not source or avail > (source.botU - source.playerU) then source = r end
                end
            end
            if not source then
                for _, r in ipairs(regions) do
                    local avail = r.botU - r.playerU
                    if avail > 1 then
                        if not source or avail > (source.botU - source.playerU) then source = r end
                    end
                end
            end
            if source then
                pendingOut[source.name] = (pendingOut[source.name] or 0) + 1
                pendingIn[dest.name]    = (pendingIn[dest.name]    or 0) + 1
                msg("  → movement " .. i .. ": " .. rc(source.name) .. " → " .. rc(dest.name), CARD_COLORS.Placement)
                if dest.playerU > 0 then
                    msg("  ⚔ BATTLE in " .. rc(dest.name) .. " — press the battle button!", CARD_COLORS.General)
                end
                local srcZone  = getObjectFromGUID(REGION_BY_NAME[source.name])
                local destZone = getObjectFromGUID(REGION_BY_NAME[dest.name])
                if srcZone and destZone then
                    local destPos = destZone.getPosition()
                    local slot = unitsPendingInRegion[dest.name] or 0
                    for _, obj in ipairs(srcZone.getObjects()) do
                        if obj.hasTag("Unit") and obj.hasTag(botName) and not movedUnitGuids[obj.getGUID()] then
                            movedUnitGuids[obj.getGUID()] = true
                            obj.setPositionSmooth({destPos.x + slot * 0.5, destPos.y + 0.5, destPos.z}, false, false)
                            unitsPendingInRegion[dest.name] = slot + 1
                            break
                        end
                    end
                end
            else
                msg("  → movement " .. i .. ": target " .. rc(dest.name) .. " — no movable unit")
            end
        end
    end
end

local function resolvePurpleCard(card, botSide)
    local guid = card.obj and card.obj.getGUID()
    local data = guid and PURPLE_CARD_DATA[guid]
    if not data then
        if guid then msg("PURPLE card — add GUID " .. guid .. " to PURPLE_CARD_DATA to automate") end
        msg("PURPLE card: remove player coins → remove player units → move bot units (manual)")
        return
    end
    if data.coins and data.coins > 0 then removePlayerCoins(botSide, data.coins) end
    if data.unitRemove and data.unitRemove > 0 then removePlayerUnits(botSide, data.unitRemove) end
    if data.move and data.move > 0 then
        local moveCount = hasEffect("Ents_TripleManeuver") and data.move * 3 or data.move
        if hasEffect("Ents_TripleManeuver") then msg("  → ×3 movement (Ents token)") end
        resolvePurpleMovement(botSide, moveCount)
    end
end

resolveGreyHavens = function(botSide)
    local counts  = getBotRaceCounts(botSide)
    local raceOrder = {"Elves", "Dwarves", "Hobbits", "Humans", "Ents", "Wizards"}
    local chosenRace, bestCount = nil, -1
    for _, race in ipairs(raceOrder) do
        local n = counts[race] or 0
        local raceData = alliances[race]
        if raceData and raceData.pos and n > bestCount then
            bestCount = n
            chosenRace = race
        end
    end
    if not chosenRace then
        for _, race in ipairs(raceOrder) do
            if alliances[race] and alliances[race].pos then chosenRace = race; break end
        end
    end
    if not chosenRace then
        msg("  → advisory: take top 2 tokens of any Race, keep 1")
        return
    end

    local lz   = getObjectFromGUID(players[botSide].playZones["Landmark"])
    local lp   = lz and lz.getPosition() or {x=0, y=1.7, z=0}
    local xOff = (botSide == "Red") and -15.15 or 15.15
    local dest = {lp.x + xOff, lp.y + 0.3, lp.z - 4.9 - botTokenCount * 2.5}

    msg("  → Grey Havens: reveal 2 " .. chosenRace .. " tokens — keep best (die roll), return other")
    local tokenObj = takeRaceToken(chosenRace, dest)
    players.addAlliance(players[botSide], chosenRace)
    botTokenCount = botTokenCount + 1
    claimAllianceToken(tokenObj and tokenObj.getGUID(), botSide, nil)
end

local function resolveGreenCard(obj, botSide, decision)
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

    -- Destination: token slots column on bot board (mirrored per side)
    local lz   = getObjectFromGUID(players[botSide].playZones["Landmark"])
    local lp   = lz and lz.getPosition() or {x=0, y=1.7, z=0}
    local xOff = (botSide == "Red") and -15.15 or 15.15
    local dest = {lp.x + xOff, lp.y + 0.3, lp.z - 4.9 - botTokenCount * 2.5}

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
        local eb = hasEffect("Hobbits_Eagle") and 1 or 0
        msg("  Alliance: " .. (#distinct + eb) .. "/6 race symbols" .. (eb == 1 and " (+Eagle)" or "") .. " — " .. table.concat(distinct, ", "), CARD_COLORS.Green)
        return
    end

    local tokenObj = takeRaceToken(chosenRace, dest)
    players.addAlliance(players[botSide], chosenRace)
    botTokenCount = botTokenCount + 1
    claimAllianceToken(tokenObj and tokenObj.getGUID(), botSide, decision)

    local eagleBonus  = hasEffect("Hobbits_Eagle") and 1 or 0
    local eagleNote   = eagleBonus == 1 and " (+Eagle)" or ""
    local totalSyms   = #distinct + eagleBonus
    local needed      = 6 - totalSyms
    table.sort(distinct)
    if totalSyms >= 6 then
        msg("ALLIANCE VICTORY: 6 race symbols" .. eagleNote .. "!", CARD_COLORS.Green)
    else
        msg("Alliance: " .. totalSyms .. "/6 race symbols" .. eagleNote .. " — need " .. needed .. " more | races: " .. table.concat(distinct, ", "), CARD_COLORS.Green)
    end
end

function bot.debugFortressPos()
    for guid, regionName in pairs(REGION_NAMES) do
        local zone = getObjectFromGUID(guid)
        if zone then
            for _, obj in ipairs(zone.getObjects()) do
                if obj.hasTag("Fortress") then
                    local p = obj.getPosition()
                    printToAll(string.format("%s: x=%.2f y=%.2f z=%.2f", regionName, p.x, p.y, p.z))
                end
            end
        end
    end
end

function bot.debugRegions(botSide)
    botSide = botSide or "Sauron"
    local botName = players[botSide] and players[botSide].name or botSide
    for _, guid in ipairs(REGION_ZONE_GUIDS) do
        local zone = getObjectFromGUID(guid)
        local regionName = REGION_NAMES[guid] or guid
        if not zone then
            printToAll("[FF4444]" .. regionName .. " [" .. guid .. "]: ZONE NOT FOUND[-]")
        else
            local botU, playerU, botFort, playerFort = 0, 0, false, false
            for _, obj in ipairs(zone.getObjects()) do
                if obj.hasTag("Unit") then
                    if obj.hasTag(botName) then botU = botU + 1 else playerU = playerU + 1 end
                elseif obj.hasTag("Fortress") then
                    if obj.hasTag(botName) then botFort = true else playerFort = true end
                end
            end
            printToAll(string.format("%s: botU=%d playerU=%d botFort=%s playerFort=%s",
                regionName, botU, playerU, tostring(botFort), tostring(playerFort)))
        end
    end
end

function bot.debugDiscardPos()
    local lines = {}
    for _, obj in ipairs(getAllObjects()) do
        if obj.type == "Deck" or obj.type == "Card" then
            local p = obj.getPosition()
            local qty = obj.type == "Deck" and ("x" .. tostring(#obj.getObjects())) or ""
            table.insert(lines, string.format("[%s%s] %s: x=%.2f z=%.2f", obj.type, qty, obj.getName(), p.x, p.z))
        end
    end
    table.sort(lines)
    local chunkSize = 8
    for i = 1, #lines, chunkSize do
        local chunk = {}
        for j = i, math.min(i + chunkSize - 1, #lines) do
            table.insert(chunk, lines[j])
        end
        printToAll(table.concat(chunk, "\n"))
    end
end

function bot.debugTakeToken(botSide)
    local side = botSide or Global.getVar("game") and Global.getTable("game").botSide or "Red"
    local lz   = getObjectFromGUID(players[side].playZones["Landmark"])
    local lp   = lz and lz.getPosition() or {x=0, y=1.7, z=0}
    local xOff = (side == "Red") and -15.15 or 15.15
    local dest = {lp.x + xOff, lp.y + 0.3, lp.z - 4.9 - botTokenCount * 2.5}
    takeRaceToken("Elves", dest)
    botTokenCount = botTokenCount + 1
    msg("DEBUG: placed Elves token (slot " .. (botTokenCount - 1) .. ")")
end

local function announceCardEffect(card, botSide, decision)
    local hint = card.colorHint
    local obj  = card.obj
    local isBlue   = obj and obj.hasTag("Blue")
    local isRed    = obj and obj.hasTag("Red")
    local isGreen  = obj and obj.hasTag("Green")
    local isYellow = obj and obj.hasTag("Yellow")
    local isPurple = obj and obj.hasTag("Purple")

    if isRed    then currentMsgColor = CARD_COLORS.Red
    elseif isYellow then currentMsgColor = CARD_COLORS.Yellow
    elseif isGreen  then currentMsgColor = CARD_COLORS.Green
    elseif isBlue   then currentMsgColor = CARD_COLORS.Blue
    elseif isPurple then currentMsgColor = CARD_COLORS.Purple
    end

    local function resolveRedCard()
        local redData = obj and RED_CARD_DATA[obj.getGUID()]
        local allowed = redData and redData.regions or nil
        local units   = redData and redData.units   or 2
        if hasEffect("Elves_RedCard") then allowed = nil end
        local passes = hasEffect("Wizards_DoubleUnits") and 2 or 1
        for _ = 1, passes do
            local target = advisePlacement(botSide, units, allowed)
            if target then
                lastRedTarget = target
                placeUnitsInRegion(botSide, target, units)
            end
        end
        if not redData and obj then
            msg("  (add GUID " .. obj.getGUID() .. " to RED_CARD_DATA to automate)")
        end
        if hasEffect("Humans_ExtraUnit") then
            msg("  → +1 unit (Humans token)")
            local target = advisePlacement(botSide, 1, allowed)
            if target then placeUnitsInRegion(botSide, target, 1) end
        end
    end

    local function resolveBlueCard()
        local guid = obj and obj.getGUID()
        local rings = (guid and BLUE_CARD_RINGS[guid]) or 1
        if guid and not BLUE_CARD_RINGS[guid] then
            msg("BLUE card → quest +1 (add GUID " .. guid .. " to BLUE_CARD_RINGS)")
        else
            msg("BLUE card → quest +" .. rings)
        end
        local function doStep(n)
            if n > rings then return end
            advanceQuestTrack(botSide)
            Wait.time(function() doStep(n + 1) end, 0.6)
        end
        doStep(1)
        if hasEffect("Hobbits_RedUnits") then
            msg("  → unit placement in any region (Hobbits token: blue card)")
            local target = advisePlacement(botSide, 1, nil)
            if target then placeUnitsInRegion(botSide, target, 1) end
        end
    end

    local function doGreenCard()
        resolveGreenCard(obj, botSide, decision)
        if hasEffect("Dwarves_PurpleMovement") then
            msg("  → 2 movements (Dwarves token: green card)", CARD_COLORS.Placement)
            resolvePurpleMovement(botSide, 2)
        end
    end

    local function doYellowCard(label)
        local coinVal = getYellowCoinValue(obj)
        if coinVal > 0 then
            players.addCoins(players[botSide], coinVal)
            msg((label or "YELLOW") .. " card → bot takes " .. coinVal .. " coin(s) from supply.")
        else
            msg((label or "YELLOW") .. " card → bot collects coins.")
        end
        if hasEffect("Humans_QuestYellow") then
            advanceQuestTrack(botSide)
            msg("  → quest +1 (Humans token)")
        end
    end

    if hint == "Purple" or (isPurple and hint and hint:find("Purple")) then
        resolvePurpleCard(card, botSide)
    elseif hint == "Red" then
        resolveRedCard()
    elseif hint == "BlueRed" or hint == "BlueRedPurple" then
        if isBlue then resolveBlueCard()
        elseif isPurple then resolvePurpleCard(card, botSide)
        else resolveRedCard() end
    elseif hint == "RedPurple" then
        if isPurple then resolvePurpleCard(card, botSide)
        else resolveRedCard() end
    elseif hint == "Blue" then
        resolveBlueCard()
    elseif hint == "Green" or hint == "BlueGreen" then
        if isGreen then doGreenCard()
        else resolveBlueCard() end
    elseif hint == "Yellow" then
        doYellowCard("YELLOW")
    elseif hint == "Preferred" then
        if isBlue then resolveBlueCard()
        elseif isRed then resolveRedCard()
        elseif isPurple then resolvePurpleCard(card, botSide)
        elseif isGreen then doGreenCard()
        elseif isYellow then doYellowCard("YELLOW (preferred)")
        else msg("PREFERRED card — resolve per its actual color.") end
    else
        -- Fallback: derive from actual card tags
        if isPurple then resolvePurpleCard(card, botSide)
        elseif isYellow then doYellowCard("YELLOW")
        elseif isBlue then resolveBlueCard()
        elseif isRed then resolveRedCard()
        elseif isGreen then doGreenCard()
        else msg("Play: " .. card.desc .. " — resolve its effect.") end
    end
    currentMsgColor = nil
end

local function findChapterDiscard()
    -- First: named deck (set up at game start)
    for _, obj in ipairs(getAllObjects()) do
        if obj.getName() == "Discard Pile" and (obj.type == "Deck" or obj.type == "Card") then
            return obj
        end
    end
    -- Fallback: any Deck near the discard zone (skips the unnamed placeholder Card)
    for _, obj in ipairs(getAllObjects()) do
        if obj.type == "Deck" then
            local p = obj.getPosition()
            if math.abs(p.x - 12.40) + math.abs(p.z - 18.40) < 3 then
                return obj
            end
        end
    end
    return nil
end

resolveBaradDur = function(botSide, charData)
    drawCard(function(decision, _)
        if not decision then
            msg("Barad-Dûr: no decision card available"); return
        end

        local pile = findChapterDiscard()
        if not pile then
            msg("Barad-Dûr: chapter discard pile not found"); return
        end

        local candidates = {}
        if pile.type == "Card" then
            table.insert(candidates, {tags = pile.getTags(), name = pile.getName(), guid = pile.getGUID()})
        else
            for _, data in ipairs(pile.getObjects()) do
                table.insert(candidates, {tags = data.tags or {}, name = data.name, guid = data.guid})
            end
        end

        -- Filter to cards that have at least one colour tag (skip placeholder/marker cards)
        local COLOURS = {"Red","Blue","Green","Yellow","Purple"}
        local function hasColour(tags)
            for _, t in ipairs(tags) do
                for _, c in ipairs(COLOURS) do if t == c then return true end end
            end
            return false
        end
        local filtered = {}
        for _, c in ipairs(candidates) do
            if hasColour(c.tags) then table.insert(filtered, c) end
        end
        candidates = filtered

        if #candidates == 0 then
            msg("Barad-Dûr: chapter discard pile is empty — nothing to play"); return
        end

        local function tagsMatch(tags, priorityColor, preferred)
            if priorityColor == "Preferred" then
                for _, pc in ipairs(preferred) do
                    for color in pc:gmatch("%u%l*") do
                        for _, t in ipairs(tags) do if t == color then return true end end
                    end
                end
                return false
            end
            for color in priorityColor:gmatch("%u%l*") do
                for _, t in ipairs(tags) do if t == color then return true end end
            end
            return false
        end

        local chosen = nil
        for _, priorityColor in ipairs(decision.priority) do
            for _, card in ipairs(candidates) do
                if tagsMatch(card.tags, priorityColor, charData.preferred) then chosen = card end
            end
            if chosen then break end
        end
        if not chosen then chosen = candidates[1] end

        local p = pile.getPosition()
        local chosenObj = pile.type == "Card" and pile
            or pile.takeObject({guid = chosen.guid, position = {p.x, p.y + 1, p.z}, flip = true})

        msg("Barad-Dûr: playing " .. (chosen.name ~= "" and chosen.name or "?") .. " from chapter discard", CARD_COLORS.General)
        local noRepeat = {dir = decision.dir, priority = decision.priority, repeat_ = nil}
        Wait.frames(function()
            placeCardInBotZone(chosenObj, botSide)
            Wait.frames(function()
                announceCardEffect({obj = chosenObj, desc = "from discard (Barad-Dûr)"}, botSide, noRepeat)
            end, 5)
        end, 3)
    end)
end

local function applyPowerEffect(effect, card, botSide)
    if not effect then return end
    local cardObj = card and card.obj
    if effect == "extraUnit" then
        msg("Character power: +1 unit")
        local target = lastRedTarget or advisePlacement(botSide, 1, nil)
        if target then placeUnitsInRegion(botSide, target, 1) end
    elseif effect == "purpleMove2" then
        msg("Character power: 2 purple movements")
        resolvePurpleMovement(botSide, 2)
    elseif effect == "coins3" then
        players.addCoins(players[botSide], 3)
        msg("Character power: +3 coins")
    elseif effect == "quest1" then
        msg("Character power: quest +1")
        advanceQuestTrack(botSide)
    end
end

local function applyCharacterPower(charData, card, decision, botSide)
    local cardObj  = card and card.obj
    local hasChain = cardObj and CHAIN_CARD_GUIDS[cardObj.getGUID()] == true

    if charData.powerEffect then
        local colorMatch = not charData.powerColor
            or (cardObj and cardObj.hasTag(charData.powerColor))
        if colorMatch then
            applyPowerEffect(charData.powerEffect, card, botSide)
        end
    end

    if charData.chainEffect and hasChain then
        applyPowerEffect(charData.chainEffect, card, botSide)
    end
end

resolveShire = function(botSide, charData, onDone)
    msg("LANDMARK: The Shire → reveal Decision card (evaluate top-left → bottom-right)")
    drawCard(function(decision)
        if not decision then
            msg("  → The Shire: no Decision card available")
            if onDone then onDone() end; return
        end
        local shireDecision = { dir = "LR", priority = decision.priority, repeat_ = decision.repeat_ }
        Wait.time(function()
            local card = findBotCard(shireDecision, charData, nil, true, getAllFaceUpChapterCards())
            if not card then
                msg("  → The Shire: no chapter cards available")
                if onDone then onDone() end; return
            end
            msg("PLAY: " .. card.desc, CARD_COLORS.Play)
            if card.obj then
                placeCardInBotZone(card.obj, botSide)
                Wait.time(flipUncoveredCards, 0.8)
            end
            announceCardEffect(card, botSide, shireDecision)
            applyCharacterPower(charData, card, shireDecision, botSide)
            if onDone then onDone() end
        end, 1.5)
    end)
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
    botHeldEffects        = {}
    tokenExtraTurn        = false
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
    currentCharacter       = character
    movedUnitGuids         = {}
    unitsPendingInRegion   = {}
    lastRedTarget          = nil

    local sideName = botSide == "Red" and "Sauron" or "Fellowship"
    msg("====== " .. character .. "'s TURN (" .. sideName .. ") ======", CARD_COLORS.General)

    -- Flip any cards the player uncovered on their turn before evaluating options.
    flipUncoveredCards()

    -- Step 1: Landmark purchase check
    local botPlayer  = players[botSide]
    local botCoins   = players.getCoinCount(botPlayer)
    local baseCost   = LANDMARK_BASE_COST[chapterCount] or 2
    local available  = getAvailableLandmarks()

    -- Count fortress pawns physically on the board (not units)
    local botFortCount = 0
    for _, r in ipairs(getRegionData(botSide)) do
        if r.botFort then botFortCount = botFortCount + 1 end
    end

    local cost = hasEffect("Dwarves_NoCost") and baseCost or (baseCost + botFortCount)

    local costBreakdown = hasEffect("Dwarves_NoCost")
        and (baseCost .. " base, +" .. botFortCount .. " fortress cost waived by Dwarves token")
        or  (baseCost .. " base + " .. botFortCount .. " fortresses")
    msg("Coins: " .. botCoins
        .. " | Landmark cost: " .. cost
        .. " (" .. costBreakdown .. ")"
        .. " | Available tiles: " .. #available, CARD_COLORS.General)

    if botCoins >= cost and #available > 0 then
        local chosen
        -- Check if any available landmark places a fortress in a region we don't yet control
        local occupiedForts = {}
        for _, r in ipairs(getRegionData(botSide)) do
            if r.botFort then occupiedForts[r.name] = true end
        end
        local victoryLandmark = nil
        for _, lm in ipairs(available) do
            local data = LANDMARK_DATA[lm.obj.getGUID()]
            if data and data.region and not occupiedForts[data.region] and botFortCount == 6 then
                victoryLandmark = lm
                break
            end
        end
        if victoryLandmark then
            chosen = victoryLandmark
            msg("LANDMARK: " .. chosen.name .. " → CONQUER VICTORY! Cost: " .. cost .. " coins.")
        else
            local roll = math.random(6)
            local pick = math.min(roll, #available)
            chosen = available[pick]
            msg("LANDMARK: Roll d6 = " .. roll .. " → " .. chosen.name .. ". Cost: " .. cost .. " coins.")
        end
        placeLandmarkTile(chosen.obj, botSide)
        players.removeCoins(botPlayer, cost)
        resolveLandmarkEffect(chosen.obj, botSide, charData, function()
            if hasEffect("Dwarves_NoRepeatLandmark") and not skipRepeat then
                broadcast("EXTRA TURN (Dwarves token: landmark purchased)", CARD_COLORS.General)
                Wait.time(function()
                    bot.takeTurn(botSide, character, chapterCount, true)
                end, 2)
                return
            end
            msg("====== BOT TURN END — your turn ======", CARD_COLORS.General)
            Wait.time(botEndTurn, 1.0)
        end)
        return true
    end

    -- Step 2: Draw Decision card — handles reshuffle transparently if deck is empty
    drawCard(function(decision, cardIdx)
        if not decision then
            msg("No Decision cards available. Bot passes.")
            msg("====== BOT TURN END — your turn ======", CARD_COLORS.General)
            botEndTurn()
            return
        end


        -- Pause so the card flip is visible before the chapter card action
        Wait.time(function()
            -- Step 3: Pick chapter card
            local card = findBotCard(decision, charData, chapterCount)
            if not card then
                msg("No chapter cards in play. Bot passes.")
                msg("====== BOT TURN END — your turn ======", CARD_COLORS.General)
                botEndTurn()
                return
            end
            msg("PLAY: " .. card.desc, CARD_COLORS.Play)
            if card.obj then
                placeCardInBotZone(card.obj, botSide)
                Wait.time(flipUncoveredCards, 0.8)
            end
            announceCardEffect(card, botSide, decision)
            applyCharacterPower(charData, card, decision, botSide)
            local repeatMatch = false
            if not skipRepeat and charData.repeatSyms then
                for _, sym in ipairs(charData.repeatSyms) do
                    if decision.repeat_ == sym then repeatMatch = true; break end
                end
            end
            -- Elves_NoRepeatYellow: grant extra turn when yellow card played (unless already repeating)
            if hasEffect("Elves_NoRepeatYellow") and card.obj and card.obj.hasTag("Yellow") and not repeatMatch then
                tokenExtraTurn = true
                broadcast("EXTRA TURN (Elves token: yellow card played)", CARD_COLORS.Yellow)
            end
            if repeatMatch then
                questExtraTurn = false
                tokenExtraTurn = false
                broadcast("EXTRA TURN (decision card repeat symbol)", CARD_COLORS.General)
                Wait.time(function()
                    bot.takeTurn(botSide, character, chapterCount, true)
                end, 2)
                return
            end
            if questExtraTurn then
                questExtraTurn = false
                broadcast("EXTRA TURN (quest bonus: score 9)", CARD_COLORS.General)
                Wait.time(function()
                    bot.takeTurn(botSide, character, chapterCount, true)
                end, 2)
                return
            end
            if tokenExtraTurn then
                tokenExtraTurn = false
                broadcast("EXTRA TURN (alliance token bonus)", CARD_COLORS.General)
                Wait.time(function()
                    bot.takeTurn(botSide, character, chapterCount, true)
                end, 2)
                return
            end
            msg("====== BOT TURN END — your turn ======", CARD_COLORS.General)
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
        discardGuids   = discardGuids,
        deckPos        = deckPos,
        revealPos      = revealPos,
        botHeldEffects = botHeldEffects,
    }
end

-- Restore state in onLoad().
function bot.restoreState(saved)
    if not saved then return end
    soloDiscardObjs = {}
    deckPos         = saved.deckPos        or deckPos
    revealPos       = saved.revealPos      or revealPos
    botHeldEffects  = saved.botHeldEffects or {}
    if saved.discardGuids then
        for _, guid in ipairs(saved.discardGuids) do
            local obj = getObjectFromGUID(guid)
            if obj then table.insert(soloDiscardObjs, obj) end
        end
    end
end

return bot
