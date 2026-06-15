local players = {
    ["Yellow"] = {
        name = "Fellowship",
        score = 0,
        regions = {
            ["Enedwaith"] = false,
            ["Gondor"] = false,
            ["Rohan"] = false,
            ["Lindon"] = false,
            ["Rhovanion"] = false,
            ["Arnor"] = true,
            ["Mordor"] = false
        },
        landmarks = {
            ["Barad-Dûr"] = false,
            ["Helm’s Deep"] = false,
            ["Isengard"] = false,
            ["Bree"] = false,
            ["Erebor"] = false,
            ["Minas Tirith"] = false,
            ["Grey Havens"] = false,
            ["The Shire"] = false,
            ["Grond"] = false
        },
        alliances = {
            ["Dwarves"] = false,
            ["Elves"] = false,
            ["Hobbits"] = false,
            ["Humans"] = false,
            ["Ents"] = false,
            ["Wizards"] = false,
            ["Eagles"] = false
        },
        passiveEffects = {["Yellow"] = {}, ["Blue"] = {}, ["Green"] = {}, ["Red"] = {}, ["Purple"] = {}, ["Landmark"] = {}},
        movesLeft = 0,
        newRegion = "",
        skills = {["Ruse"] = 0, ["Strength"] = 0, ["Courage"] = 0, ["Knowledge"] = 0, ["Leadership"] = 0},
        playZones = {["Skill"] = "2aecee", ["Yellow"] = "0a041e", ["Blue"] = "5b6b27", ["Green"] = "2c6509", ["Red"] = "34171f", ["Purple"] = "f2db0e", ["Landmark"] = "a4b9d6", ["Allies"] = "964d61"},
        coinBag = "292fbe",
        tracker = {guid = "e96f15", posX = "-5.56", offset = 0.837},
        fontColor = "Yellow"

    },
    ["Red"] = {
        name = "Sauron",
        score = 0,
        scoreLock = 0,
        regions = {
            ["Enedwaith"] = false,
            ["Gondor"] = false,
            ["Rohan"] = false,
            ["Lindon"] = false,
            ["Rhovanion"] = false,
            ["Arnor"] = false,
            ["Mordor"] = true
        },
        alliances = {
            ["Dwarves"] = false,
            ["Elves"] = false,
            ["Hobbits"] = false,
            ["Humans"] = false,
            ["Ents"] = false,
            ["Wizards"] = false,
            ["Eagles"] = false
        },
        landmarks = {
            ["Barad-Dûr"] = false,
            ["Helm’s Deep"] = false,
            ["Isengard"] = false,
            ["Bree"] = false,
            ["Erebor"] = false,
            ["Minas Tirith"] = false,
            ["Grey Havens"] = false,
            ["The Shire"] = false,
            ["Grond"] = false
        },
        passiveEffects = {["Yellow"] = {}, ["Blue"] = {}, ["Green"] = {}, ["Red"] = {}, ["Purple"] = {}, ["Landmark"] = {}},
        movesLeft = 0,
        newRegion = "",
        skills = {["Ruse"] = 0, ["Strength"] = 0, ["Courage"] = 0, ["Knowledge"] = 0, ["Leadership"] = 0},
        playZones = {["Skill"] = "3f0f1e", ["Yellow"] = "d3ed3d", ["Blue"] = "b8ae9c", ["Green"] = "fc1d0e", ["Red"] = "bcf348", ["Purple"] = "366560", ["Landmark"] = "dd1e57", ["Allies"] = "1abe3e"},
        coinBag = "6f7684",
        tracker = {guid = "cec60a", posX = "-11.48", offset = 0.83},
        fontColor = "Black"
    }
}

local alliances = require("alliances")
local sounds = require("sounds")
local ui = require("ui")
local loc = require("localization")

local colorList = {"Red", "Yellow"}
local sides = {"Sauron", "Fellowship"}

local questBonuses = {
    [3] = "Coin",
    [6] = "NewUnit",
    [9] = "Turn",
    [12] = "DestroyFortress"
}

local questLandmarks = {["Isengard"] = 1, ["Minas Tirith"] = 2}

local ringStreak = 0
local clickStreak = 0
local totalCount = 0
local streakTimer = nil

local powerTokenGuid = ""

local player = {}

--- Starts a player's turn and updates UI accordingly
-- @param color string The player color ("Red" or "Yellow")
function player.turn(color)
    local player_ = players[color]
    player_.newRegion = ""

    if not Turns.enable then
        ui.showTurnUI(color)
    else
        print("Turn enabled, passing to -> " .. color)
        Wait.time(function ()
            ui.showTurnUI(table.concat(colorList, "|"))
        end, 2)
        Turns.turn_color = color
    end

    local name = loc.get("players", LANG)[player_.name]
    broadcastToAll(string.format(loc.get("PLAYER_TURN", LANG), name), colors[player_.fontColor])
end

--- Attempts to end a player's turn with validation checks
-- @param color string The player color ("Red" or "Yellow")
-- @return boolean Whether the turn was successfully ended
function player.endTurn(color)
    local player_ = players[color]

    if player_.movesLeft > 0 and player_.score < 14 then
        broadcastToColor(string.format(loc.get("QUEST_ALERT", LANG), player_.movesLeft), color, colors["Red"])
        return false
    end

    sounds.play("End Turn")
    ui.hideTurnUI(color)

    local newRegion = player_.newRegion
    if newRegion ~= "" and Global.getVar('LOGGING') then
        local region = loc.get("regions", LANG)[newRegion]
        if LANG == "ua" then region = region .. "i" end
        broadcastToAll(string.format("[%s]" .. loc.get("BUILD_FORTRESS", LANG) .. "[-]", colors.regions[newRegion], loc.get("players", LANG)[player_.name], region), "White")
    end
    return true
end

--- Adds one point to a player's score
-- @param color string The player color ("Red" or "Yellow")
function player.addScore(color)
    local player_ = players[color]
    local name = player_.name

    if name == "Sauron" and player_.scoreLock > 0 then
        local token = getObjectFromGUID(powerTokenGuid)
        if not token then return end
        if token.getQuantity() == -1 then
            players["Red"].scoreLock = 0
            token.destruct()
        else
            token.takeObject().destruct()
        end
        player_.movesLeft = math.max(0, player_.movesLeft - 1)
        ui.updateQuestPanel({movesLeft = player_.movesLeft, lockLeft = player_.scoreLock, playerSide = name})
        return
    end

    local oldScore = players[color].score
    players[color].score = math.min(players[color].score + 1, 14)
    if oldScore == players[color].score then return end

    player.moveRingQuest(color)
end

function player.removeScore(color)
    local oldScore = players[color].score
    players[color].score = math.max(players[color].score - 1, 0)
    if oldScore == players[color].score then return end

    player.moveRingQuest(color)
end

function player.removeScoreLock()
    local token = getObjectFromGUID("7eaeec")
end

function player.updateSauronScoreLock(amount, guid)
    if guid then powerTokenGuid = guid end

    local newValue = math.max(0, players["Red"].scoreLock + amount)
    players["Red"].scoreLock = math.min(newValue, 14)
    ui.updateQuestPanel({lockLeft = players["Red"].scoreLock, playerSide = players["Red"].name})
    if amount > 0 then
        printToAll(string.format(loc.get("SAURON_SCORE_LOCKED", LANG), colors.cards["Allies"], colors.allies["Sauron"], players["Red"].scoreLock))
    end
end

function player.getNazgulPowerTokenGUID()
    return powerTokenGuid
end

function player.moveRingQuest(color)
    local player_ = players[color]
    local name = player_.name
    local tracker = player_.tracker
    local obj = getObjectFromGUID(tracker.guid)

    player_.movesLeft = math.max(0, player_.movesLeft - 1)

    ui.updateQuestPanel({movesLeft = player_.movesLeft, playerSide = name})

    if not obj then
        log("Can't find tracker for " .. player_.name)
        return
    end

    if obj.resting then tracker.posX = obj.getPosition()[1] ringStreak = 0 end

    ringStreak = ringStreak + 1

    if name == "Fellowship" then
        local nazgul = getObjectFromGUID(players["Red"].tracker.guid)
        if nazgul then
            nazgul.jointTo()
            obj.addAttachment(nazgul)
            if powerTokenGuid ~= "" then
                local token = getObjectFromGUID(powerTokenGuid)
                if token then token.jointTo() obj.addAttachment(token) end
            end
        end
    else
        obj.jointTo()
    end

    --local sideCoef = (side == "left") and -1 or 1
    local sideCoef = 1
    local newPos = obj.getPosition()
    newPos[1] = tracker.posX + (ringStreak * tracker.offset * sideCoef)
    newPos[3] = newPos[3] - 0.004 * sideCoef
    obj.setPositionSmooth(newPos, false, true)

    if name == "Fellowship" then
        Wait.condition(function()
            obj.removeAttachments()
            local nazgul = getObjectFromGUID(players["Red"].tracker.guid)
            if nazgul then
                nazgul.jointTo(tracker, {type = 'Fixed'})
            end
        end, function() return obj.resting end)
    end

    ui.updateTracker(players["Red"].score, players["Yellow"].score)

    --if side == "left" then return end

    -- Bonus notification: private to the player normally, but broadcastToAll in solo mode
    -- because the bot's seat has no seated player and broadcastToColor would error.
    if player_.score % 3 == 0 then
        local bonus = "– ".. string.format(loc.get("effects", LANG)[questBonuses[player_.score]]) .. " –"
        if game and game.solo then
            broadcastToAll(bonus, colors["Silver"])
        else
            broadcastToColor(bonus, color, colors["Silver"])
        end
    end

    if not Global.getVar('LOGGING') then return end

    if streakTimer then
        Wait.stop(streakTimer)
        streakTimer = nil
    end

    clickStreak = clickStreak + 1
    totalCount = totalCount + 1

    streakTimer = Wait.time(function()

        printToAll(string.format(loc.get("QUEST_ADVANCE", LANG) .. " ([FFCE00]x%d[-])", loc.get("players", LANG)[player_.name], totalCount), colors["Blue"])
        clickStreak = 0
        totalCount = 0
        streakTimer = nil
    end, 0.3)
end

function player.addAbility(player_, trigger, effect, race)
    player_.passiveEffects[trigger][effect] = {isPresent = true, race = race}
end

function player.removeAbility(player_, trigger, effect)
    player_.passiveEffects[trigger][effect] = {isPresent = false, race = "none"}
end

function player.addRegion(player_, region)
    if player_.regions[region] then return end
    player_.regions[region] = true

    local count = player.getRegionsCount(player_)
    ui.updateRegionCounter(player_.name, count)
end

function player.loseRegion(player_, region)
    player_.regions[region] = false

    local count = player.getRegionsCount(player_)
    ui.updateRegionCounter(player_.name, count)
end

function player.addSkill(player_, skill)
    if skill.amount == 9 then return end
    player_.skills[skill.name] = player_.skills[skill.name] + skill.amount
    ui.updateSkill(player_.name, skill.name, player_.skills[skill.name])
end

function player.removeSkill(player_, skill)
    if skill.amount == 9 then return end
    player_.skills[skill.name] = math.max(0, player_.skills[skill.name] - skill.amount)
    ui.updateSkill(player_.name, skill.name, player_.skills[skill.name])
end

function player.setNewRegion(color,  region)
    players[color].newRegion = region
end

function player.resetNewRegion(color)
    players[color].newRegion = ""
end

function player.addAlliance(player_, race)
    if player_.alliances[race] then return end
    player_.alliances[race] = true
    ui.updateAlliance(player_.name, race, true)
end

function player.removeAlliance(player_, race)
    player_.alliances[race] = false
    ui.updateAlliance(player_.name, race, false)
end

function player.haveRace(player_, race)
    local zone = getObjectFromGUID(player_.playZones["Green"])
    if not zone then return false end

    for _, obj in ipairs(zone.getObjects()) do
        if alliances.getAlliance(obj.getGMNotes()) == race then return true end
    end
    return false
end

function player.updateLandmark(player_, landmark)
    if landmark == "" or landmark == nil then return end

    local built = not player_.landmarks[landmark]
    player_.landmarks[landmark] = built

    if questLandmarks[landmark] then
        player_.movesLeft = math.max(0, player_.movesLeft + questLandmarks[landmark] * (built and 1 or -1))
        ui.updateQuestPanel({movesLeft = player_.movesLeft, playerSide = player_.name})
    end
end

function player.getLandmarkCount(player_)
    local count = 0
    for _, built in pairs(player_.landmarks) do
        if built then count = count + 1 end
    end
    return count
end

function player.getLandmarks(player_)
    local landmarks = {}
    for name, built in pairs(player_.landmarks) do
        name = name:gsub("[‘’´`]", "'")   -- Replace curly apostrophes and accents with straight '
        name = name:gsub("[“”]", '"')
        if built then table.insert(landmarks, name) end
    end
    return landmarks
end

function player.getCoinCount(player_)
    return getObjectFromGUID(player_.coinBag).getQuantity()
end

local COIN_CHEST_GUID = "7406d0"

function player.addCoins(player_, n)
    local chest = getObjectFromGUID(COIN_CHEST_GUID)
    local bag   = getObjectFromGUID(player_.coinBag)
    if not chest or not bag or n < 1 then return end
    for i = 1, n do
        Wait.time(function()
            bag.putObject(chest.takeObject())
        end, (i - 1) * 0.2)
    end
    Wait.time(function() bag.call("refreshCounter") end, n * 0.2 + 0.3)
end

function player.removeCoins(player_, n)
    local chest = getObjectFromGUID(COIN_CHEST_GUID)
    local bag   = getObjectFromGUID(player_.coinBag)
    if not chest or not bag or n < 1 then return end
    local toRemove = math.min(n, bag.getQuantity())
    for i = 1, toRemove do
        Wait.time(function()
            chest.putObject(bag.takeObject())
        end, (i - 1) * 0.2)
    end
    Wait.time(function() bag.call("refreshCounter") end, toRemove * 0.2 + 0.3)
end

function player.getRacesCount(player_)
    local raceCount = 0
    for _, available in pairs(player_.alliances) do
        if available then raceCount = raceCount + 1 end
    end
    return raceCount
end

function player.getRace(player_)
    local races = {}
    for race, ally in pairs(player_.alliances) do
        if ally then table.insert(races, race) end
    end
    return races
end

function player.getRegionsCount(player_)
    local landCount = 0
    for _, present in pairs(player_.regions) do
        if present then landCount = landCount + 1 end
    end
    return landCount
end

function player.getColor(index)
    return colorList[index]
end

function player.getSide(index)
    return sides[index]
end

function player.getSides()
    return sides
end

function player.getPlayerBySide(side)
    return players[players.getSideColor(side)]
end

function player.getSideByColor(color)
    return players[color].name
end

function player.getSideColor(side)
    return side == "Sauron" and colorList[1] or colorList[2]
end

setmetatable(players, { __index = player })

return players
