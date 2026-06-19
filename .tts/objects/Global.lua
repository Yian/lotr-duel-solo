--===============================================================.
--==== @@@ @@* @@@@@ @@@ @@ = @@@@@@ @@  @@   @@@  @@@ == @@ ====.
--====  @@ @@ :@  @@ @@% @@ = @@  @  @@  @@  @@@@  @@@ == @@ ====.
--===== @@@@  .@- @@ @@% @@ = @@@    @@  @@  @@@@  @@@ == @@ ====.
--=====  @@@  .@- @@ @@% @@ =    @@@ @@@@@@  @  @@ @@@ == @@ ====.
--====== @@   .@: @@ @@# @@ = @@  @@ @@  @@  @@@@@ @@@ == @@ ====.
--====== @@:  *@  @@ @@  @@ = @@  @@ @@  @@ @@@ @@ @@@    @@   .=.
--====== @@  . @@@@   @@@@     @@@@  @@  @@ @@  @@ @@@@@  @@@@@.=.
--======    -=      -      @ =                                 .=.
--======================= @  ================      ==============.
--======================  @ ================= @@@@ ==============.
--=====================: @  =================  @@@ ==============.
--===================== #  ====---============  @@ ==============.
--====================  @ ====     .=========== @@ ==============.
--==================== @  ===  @@@:  ==========  @ ==============.
--===================  @ .    @@@@@@    ======== @ ==============.
--==================  @  :@@@@@@@@@@@@@ =====..  @  =============.
--=================- @@ =:   @@@@@@@@   ==    @  @@ =============.
--=================  @  ==== @@@@@@@@      @@@@@@@@ =============.
--===============   @   ===-  @@@@@@@@@@@@@@@@@@  % =============.
--=============== @@@@@      @@@@@@@@@@@@@@@@@@@  @ =============.
--===============  @@@@@@@@@@@@@@@@@@@@@@@@@@@@@  @ =============.
--===============     @@@@@@@@@@@@@@@@@@@@@@      @ =============.
--=============== @ = @@@@@@@@@@@@@@@@@@@@   ==== @ =============.
--===============   = @@@@@ @@@@@@@@@@@@   ====== @ =============.
--===================       @@@@@@@@@@@@ ======== @ =============.
--========================  @@@@@@@@@@@@  ======= @ =============.
--======================== @@@@@@@@@@@@@@ ======= @ =============.
--======================== @@@@@@@@@@@@@@  ====== @ =============.
--=======================  @@@@@@@@@@@@@@@ ====== @ =============.
--======================. @@@@@@@@@@@@@@@@  ===== @ =============.
--======================  @@@@@@@@@@@@@@@@@  ==== @ =============.
--=====================  @@@@@@@@@@@@@@@@@@@ :===:*:=============.
--====================  @@@@@@@@@@@@@@@@@@@@  .==================.
--==================   @@@@@@@@@@@@@@@@@@@@@@* ==================.
--==============-    @@@@@@@@@@@@@@@@@@@@@@@@@  -================.
--==============-*@@@@@.@@@@@@@@@@@@@@@@@@@@@@@ .================.
--==============-         @@@@@@@@@@@@@@@@@@@@@%.================.
--==================---=:          @=@=         .---===---=======.
--========                      =                            ====.
--======== @@  @@  @@@@@ @@@@@@ = @@@@@@  @@@  @@@@@@ @@@@@@ ====.
--======== @@@ @@  @@ @@   @@   = @@  @@  @@@  @@  @+ @@  @  ====.
--======== @@@ @@  @@ @@ : @@ === @@= @@ =@ @- @@@    @@@   .====.
--======== @@@@@@  @@ @@ : @@ === @@@@@% @@ @@    @@@   -@@= ====.
--======== @@ @@@  @@ @@ : @@ === @@=    @@ @@  @  @@  @  @@ ====.
--======== @@  @@  @@ @@ - @@ === @@@ =- @@@@@ @@% @@ @@  @@ ====.
--======== @@  @@  @@@@@ = @@ === @@@ =-:@+ @@  @@@@@  @@@@  ====.
-----=====               =    ===     =-                    :==== 

local chapters = require("chapters")
local landmarks = require("landmarks")
local alliances = require("alliances")
local players = require("players")
local middleearth = require("middleearth")
local sounds = require("sounds")
local logger = require("logger")
local stats = require("stats")
local loc = require("localization")

local DEFAULT_CHARACTER = "Elrond"

local allies = require("allies")
local bot = require("bot")

local GAME_MENU = "3d0ee5"

RULES_GUID = "5c287f"
ALLIES_RULES_GUID = "11d900"
NAZGUL_GUID = "cec60a"
FRODO_GUID = "e96f15"

local CHAPTER_ZONE = "6f7947"
local ROMAN = {"I", "II", "III"}

local availableColors = {"Yellow", "Red"}
local cardCache = {}

local SOLO_REFERENCE_URL = "https://steamusercontent-a.akamaihd.net/ugc/13029194871465747464/1FEEE3850B68A5CC769B6662E39342949D3FDCDE/"
local soloRefGuid = nil
local usedCards = {}

LOGGING = true
LANG = loc.default

game = {
    currentPlayer = 1,
    chapterCount = 0,
    shire = true,
    grond = true,
    allies = false,
    solo = false,
    botSide = "Red",
    botCharacter = DEFAULT_CHARACTER,
    winner = "",
    condition = "",
    startTime = nil,
    sfx = true,
}

function onSave()
    if game.chapterCount == 0 then return end

    local data = {
        lang = LANG,
		logging = LOGGING,
        currentPlayer = game.currentPlayer,
        chapterCount = game.chapterCount,
        allies = game.allies,
        shire = game.shire,
        grond = game.grond,
        startTime = game.startTime,
        sfx = game.sfx,
        solo = game.solo,
        botSide = game.botSide,
        botCharacter = game.botCharacter,
        botState = bot.getState(),
        playerData = {}
    }
    for _, player in pairs(players) do
		local side = player.name
        data.playerData[side] = {
            score = player.score,
            movesLeft = player.movesLeft,
            skills = {},
			regions = {},
			alliances = {},
			landmarks = {},
            passive = {["Yellow"] = {}, ["Blue"] = {}, ["Green"] = {}, ["Red"] = {}, ["Landmark"] = {}}
        }
        for skill, amount in pairs(player.skills) do
            data.playerData[side].skills[skill] = amount
        end
		for race, ally in pairs(player.alliances) do
			data.playerData[side].alliances[race] = ally
		end 
		for region, present in pairs(player.regions) do
			data.playerData[side].regions[region] = present
		end
		for land, built in pairs(player.landmarks) do
			data.playerData[side].landmarks[land] = built
		end
        for color, abils in pairs(player.passiveEffects) do
            for effect, info in pairs(abils) do
                data.playerData[side].passive[color][effect] = info
            end
        end
    end
    local save = JSON.encode(data)
    return save
end

function onLoad(save)
    for _, player in ipairs(Player.getPlayers()) do
        assignPlayerColor(player)
    end

    middleearth.initUnits()

    if save ~= "" then
        local data = JSON.decode(save)
        LANG = data.lang
		LOGGING = data.logging
        game.currentPlayer = data.currentPlayer
        game.chapterCount = data.chapterCount
        game.allies = data.allies
        game.shire = data.shire
        game.grond = data.grond
        game.sfx = data.sfx
        game.startTime = data.startTime
        game.solo = data.solo or false
        game.botSide = data.botSide or "Red"
        game.botCharacter = data.botCharacter or DEFAULT_CHARACTER
        bot.restoreState(data.botState)

        for _, player in pairs(players) do
			local side = player.name
            player.score = data.playerData[side].score
            player.movesLeft = data.playerData[side].movesLeft
            for skill, amount in pairs(data.playerData[side].skills) do
                player.skills[skill] = amount
                self.UI.setAttribute(side .. skill, "text", amount)
            end
			for region, present in pairs(data.playerData[side].regions) do
				player.regions[region] = present
			end
			for race, ally in pairs(data.playerData[side].alliances) do
				player.alliances[race] = ally
				ui.updateAlliance(side, race, ally)
			end
			for land, built in pairs(data.playerData[side].landmarks) do
				player.landmarks[land] = built
			end
            for color, abils in pairs(data.playerData[side].passive) do
                for effect, info in pairs(abils) do
                    player.passiveEffects[color][effect] = info
                end
            end
            ui.updateQuestPanel({movesLeft = player.movesLeft, playerSide = side})
			ui.updateRegionCounter(side, players.getRegionsCount(player))
        end
		ui.updateTracker(players["Red"].score, players["Yellow"].score)
		self.UI.show("HUD")
        broadcastToAll(loc.get("SESSION_RESTORED", LANG), colors["Light Green"])

        players.turn(players.getColor(game.currentPlayer))
    end
end

--- Sets up a new game by shuffling decks and dealing initial content
function setupNewGame()
    --self.UI.show("HUD")
    if game.allies then allies.showExpansion() else allies.removeExpansion() end

    for chapter = 1, 3 do -- shuffle each chapter deck
        chapters.shuffle(chapter)
        wait(0.2)
    end

    landmarks.shuffle()
    wait(0.3)

    alliances.deal()
    wait(0.1)

    if game.solo then
        wait(0.3)
        spawnSoloComponents()
    end
end

function onCharacterCardClick(charKey)
    local menu = getObjectFromGUID("3d0ee5")
    if menu then menu.call("selectCharacterFromCard", charKey) end
end

local function destroySoloReference()
    if soloRefGuid then
        local obj = getObjectFromGUID(soloRefGuid)
        if obj then obj.destruct() end
        soloRefGuid = nil
    end
end

local function spawnSoloReference(botSide)
    destroySoloReference()
    -- Find the helpsheet nearest to the bot's landmark zone
    local lmZone = getObjectFromGUID(players[botSide].playZones["Landmark"])
    if not lmZone then return end
    local lmPos = lmZone.getPosition()
    local best, bestDist = nil, math.huge
    for _, obj in ipairs(getObjectsWithTag("Helpsheet")) do
        local p = obj.getPosition()
        local dx, dz = p.x - lmPos.x, p.z - lmPos.z
        local d = math.sqrt(dx*dx + dz*dz)
        if d < bestDist then bestDist = d; best = obj end
    end
    if not best then return end
    local pos   = best.getPosition()
    local rot   = best.getRotation()
    local scale = best.getScale()
    -- Clone the rules PDF as a template so we use a valid TTS prefab type
    local template = getObjectFromGUID(RULES_GUID)
    if not template then return end
    local data = template.getData()
    data.CustomPDF.PDFUrl  = SOLO_REFERENCE_URL
    data.CustomPDF.PDFPage = 6
    data.Nickname  = "Solo Reference"
    data.Locked    = true
    data.Transform.posX   = pos.x
    data.Transform.posY   = pos.y - 20  -- spawn below table while PDF loads
    data.Transform.posZ   = pos.z
    data.Transform.rotX   = rot.x
    data.Transform.rotY   = rot.y
    data.Transform.rotZ   = rot.z
    data.Transform.scaleX = scale.x
    data.Transform.scaleY = 1
    data.Transform.scaleZ = scale.z
    local ref = spawnObjectData({ data = data })
    if not ref then return end
    local refGuid  = ref.getGUID()
    local bestGuid = best.getGUID()
    soloRefGuid = refGuid
    Wait.time(function()
        local r = getObjectFromGUID(refGuid)
        local b = getObjectFromGUID(bestGuid)
        if not r or r.isDestroyed() or not b then return end
        local refB  = r.getBoundsNormalized()
        local bestB = b.getBoundsNormalized()
        local bs    = b.getScale()
        local sx = (bestB.size.x * bs.x) / refB.size.x
        local sz = (bestB.size.z * bs.z) / refB.size.z
        r.setScale({sx, 1, sz})
        r.setPositionSmooth({pos.x, pos.y + 0.15, pos.z}, false, true)
    end, 3.0)
end

--- Spawns the solo bot's Decision deck (12 encoded cards) in their player area
function spawnSoloComponents()
    bot.spawnDeck(game.botSide)
    spawnSoloReference(game.botSide)
end

--- Coroutine that starts a new chapter, handling setup and initialization
-- @return number Returns 1 when complete
function startNewChapterCoroutine()
    if game.chapterCount == 1 then setupNewGame() end

    landmarks.refill()
    wait(0.1)

    chapters.deal(game.chapterCount)

    if game.allies then allies.setupPowerTokens(game.chapterCount) end

    if game.chapterCount == 1 then
        if game.allies then
            allies.dealPowerTokens()
            wait(0.4)
            allies.shuffle()
            wait(0.5)
            local sides = players.getSides()
            for i = #sides, 1, -1 do
            local side = sides[i]
            local deck = allies.getDeck(side)
            if deck then deck.deal(3, players.getSideColor(side)) end
            if i > 1 then wait(0.4) end
            end
        end

        wait(0.4)
        landmarks.addPromoTiles({shire = game.shire, grond = game.grond})
    end

    --sounds.play("New Chapter")

    broadcastToAll(string.format(loc.get("CHAPTER_BEGINS", LANG), ROMAN[game.chapterCount]), colors["Golden"])
    wait(0.6)

    players.turn(players.getColor(game.currentPlayer))
    if game.solo and players.getColor(game.currentPlayer) == game.botSide then
        Wait.time(startBotTurn, 2.0)
    end
    return 1
end

--- Ends the game and announces the winner.
-- @param winner string The name of the winning player or "Tie" if the game ends in a tie
-- @param state string The state of the game ending ("conquering", "support", "quest" or "finished")
local function endGame(winner, state)
    game.winner = winner
    game.condition = state

    stats.makeSnapshot()

    MusicPlayer.pause()
    MusicPlayer.setCurrentAudioclip({
            url = "https://steamusercontent-a.akamaihd.net/ugc/43454933322939785/00984161BDCA514340DAB5204CC0D434E84D47F5/",
            title = "Awakening"
        })
    MusicPlayer.repeat_track = true

    broadcastToAll(loc.get("GAME_OVER", LANG), colors["Green"])

    if winner ~= "Tie" then
        Wait.time(function() broadcastToAll(string.format(loc.get("VICTORY." .. state, LANG), loc.get("players." .. winner, LANG)), colors["Golden"]) end, 1)
        Wait.time(function() sounds.play("Victory" .. winner) end, 1)
    else
        Wait.time(function() broadcastToAll(loc.get("TIE_GAME", LANG), colors["Silver"]) end, 1)
        Wait.time(function() sounds.play("Tie") end, 1)
    end

    setChapterCardsLock(true)

    local menu = getObjectFromGUID(GAME_MENU)
    if not menu then return end
    menu.call("showStats")
end

function setSoloMode(args)
    game.solo         = args.enabled ~= false
    game.botSide      = args.botSide      or game.botSide
    game.botCharacter = args.character    or game.botCharacter
    if not game.solo then destroySoloReference() end
end

function botEndTurn()
    local color = game.botSide
    players[color].movesLeft = 0  -- bot doesn't track moves; skip that check
    players.endTurn(color)
    cardCache = {}
    logger.refresh()
    game.currentPlayer = (game.currentPlayer % 2) + 1
    local condition, winner = checkVictoryCondition(players[color])
    if condition then
        endGame(winner, condition)
        return
    end
    -- Short wait for card animation to complete before checking if chapter is empty.
    -- Without this, a setPositionSmooth card is still physically in the zone and
    -- isChapterEmpty() returns false even though the chapter just ended.
    Wait.time(function()
        if isChapterEmpty() then
            game.chapterCount = game.chapterCount + 1
            startLuaCoroutine(Global, "startNewChapterCoroutine")
        else
            players.turn(players.getColor(game.currentPlayer))
        end
    end, 1.2)
end

function startBotTurn()
    if not game.solo or game.chapterCount < 1 then return end
    bot.takeTurn(game.botSide, game.botCharacter or "Witch-King", game.chapterCount)
end

-- @param player table The player object who clicked the button
-- @param button string The button ID that was clicked
function endTurn(player, button)
    if button ~= "-1" then return end

    local color = not Turns.enable and player.color or players.getColor(game.currentPlayer)
    if middleearth.hasConflicts() then
        broadcastToColor(loc.get("CONFLICT_WARNING", LANG), color, colors["Red"])
        return
    end
    if not players.endTurn(color) then return end

    -- setCardsUsed(cardCache)
    cardCache = {}

    logger.refresh()

    game.currentPlayer = (game.currentPlayer % 2) + 1

    local condition, winner = checkVictoryCondition(players[color])
    if condition then
        endGame(winner, condition)
        return
    end

    if isChapterEmpty() then
        game.chapterCount = game.chapterCount + 1
        startLuaCoroutine(Global, "startNewChapterCoroutine")
    else
        players.turn(players.getColor(game.currentPlayer))
        if game.solo and players.getColor(game.currentPlayer) == game.botSide then
            Wait.time(startBotTurn, 1.5)
        end
    end
end

--- Checks for victory conditions and determines winner
-- @param player table The player object to check victory conditions for
-- @return boolean, string|nil condition Whether victory condition is met, and winner name or condition type
function checkVictoryCondition(player)
    if players.getRegionsCount(player) == 7 then
        return "conquering", player.name
    elseif player.score == 14 then
        return "quest", player.name
    elseif players.getRacesCount(player) == 6 then
        return "support", player.name
    end

    if isChapterEmpty() and game.chapterCount == 3 then
        local fellowship, sauron = players.getRegionsCount(players["Yellow"]), players.getRegionsCount(players["Red"])
        local winner = fellowship > sauron and "Fellowship" or sauron > fellowship and "Sauron" or "Tie"
        return "finished", winner
    end
    -- No victory condition met
    return false, nil
end

--- Event handler for when a player conquers a region
-- @param args table Arguments containing color and region information
function onPlayerConquerRegion(args)
    local player = players[args.color]
    players.addRegion(player, args.region)
end

--- Event handler for when a player loses a region
-- @param args table Arguments containing color and region information
function onPlayerLoseRegion(args)
    local player = players[args.color]
    players.loseRegion(player, args.region)
end

--- Event handler for when a player builds a fort
-- @param args table Arguments containing color and region information
function onPlayerBuildFort(args)
    players.setNewRegion(args.color, args.region)
end

--- Event handler for when a player removes a fort
-- @param args table Arguments containing color and region information
function onPlayerRemoveFort(args)
    players.resetNewRegion(args.color)
end

function onPowerTokenPlacedNazgul(args)
    players.updateSauronScoreLock(args.amount, args.guid)
end

function onPowerTokenRemovedNazgul(args)
    players.updateSauronScoreLock(-args.amount, args.guid)
end

--- Moves the quest ring and updates player score
-- @param player table The player object
function moveQuestRing(player)
    players.addScore(player.color)
   --if side == "right" then players.addScore(player.color) else players.removeScore(player.color) end
end

--- Event handler for when an object enters a zone
-- @param zone table The zone object
-- @param obj table The object that entered the zone
function onObjectEnterZone(zone, obj)
    if game.chapterCount < 1 or zone.getGUID() == CHAPTER_ZONE then return end
    local guid = obj.getGUID()
    if usedCards[guid] then return end

    local player, zoneType = getPlayerByZone(zone)
    if not player or player.name ~= players.getSide(game.currentPlayer) then return end

    if zoneType == "Alliance" then
        onAbilityEnter(player, zone, obj)
        return
    end

    if zoneType ~= "Skill" then
        cardCache[guid] = true
    end

    local logData = processCardEffect(player, zoneType, obj, true)
    handleLogging(zoneType, guid, logData)

    if zoneType ~= "Skill" and zoneType ~= "Allies" then
        checkPassiveAbilities(player, zoneType, guid, true)
    end
end

--- Event handler for when an object leaves a zone
-- @param zone table The zone object
-- @param obj table The object that left the zone
function onObjectLeaveZone(zone, obj)
    if game.chapterCount < 1 or zone.getGUID() == CHAPTER_ZONE then return end
    local guid = obj.getGUID()
    if usedCards[guid] then return end

    local player, zoneType = getPlayerByZone(zone)
    if not player then return end

    if zoneType == "Alliance" then
        onAbilityLeave(player, zone, obj)
        return
    end

    if zoneType ~= "Skill" then
        cardCache[guid] = false
    end

    processCardEffect(player, zoneType, obj, false)

    if zoneType == "Yellow" and player.passiveEffects["Yellow"]["Quest"] then
        updateRemainingMoves(player, -1)
    end
end

function onAbilityEnter(player, zone, obj)
    local guid = obj.getGUID()
    cardCache[guid] = true

    local race, index = obj.getName(), tonumber(obj.getGMNotes())
    local ability = alliances.getAbility(race, index)

    if ability.passive then
        players.addAbility(player, ability.color, ability.name, race)
        return
    end

    local effect = ability.name
    if effect == "Eagle" then
        players.addAlliance(player, "Eagles")

        if not LOGGING then return end
        if not logger.temp(guid) then return end

        logger.print(loc.get("logs.NEW_CARD.Green", LANG), {colors.cards["Green"], player.name, "Eagles"}, colors["Green"])
    elseif effect == "Quest" then
        updateRemainingMoves(player, ability.amount)
    end
end

function onAbilityLeave(player, zone, obj)
    if usedCards[obj.getGUID()] then return end
    cardCache[obj.getGUID()] = false

    local race, index = obj.getName(), tonumber(obj.getGMNotes())
    local ability = alliances.getAbility(race, index)

    if ability.passive then
        players.removeAbility(player, ability.color, ability.name)
        return
    end

    local effect = ability.name
    if effect == "Eagle" then
        players.removeAlliance(player, "Eagles")
    elseif effect == "Quest" then
        updateRemainingMoves(player, -ability.amount)
    end
end

--- Gets the player associated with a zone
-- @param zone table The zone object to check
-- @return table, string|nil The player object and zone type, or nil if not found
function getPlayerByZone(zone)
    for _, p in pairs(players) do
        for ct, guid in pairs(p.playZones) do
            if zone.getGUID() == guid then
                return p, ct
            end
        end
    end
    if zone.hasTag("Alliance") then
        return players.getPlayerBySide(zone.getName()), "Alliance"
    end
end

function processCardEffect(player, cardType, obj, isEnter)
    local notes = obj.getGMNotes()
    local modifier = isEnter and 1 or -1

    if cardType == "Skill" then
        local skill = getSkill(notes)
        if not skill then print("Skill not found") return end
        if isEnter then
            players.addSkill(player, skill)
            return {colors.cards[cardType], loc.get("players." .. player.name, LANG), colors.skills[skill.name], loc.get("skills." .. skill.name, LANG)}
        else
            players.removeSkill(player, skill)
        end
    elseif cardType == "Blue" then
        local amount = tonumber(notes) * modifier
        updateRemainingMoves(player, amount)
    elseif cardType == "Green" then
        local race = getAlliance(notes)
        if isEnter then
            players.addAlliance(player, race)
            return {colors.cards[cardType], loc.get("players." .. player.name, LANG), loc.get("races." .. race, LANG)}
        else
            if not players.haveRace(player, race) then
                players.removeAlliance(player, race)
            end
        end
    elseif cardType == "Landmark" then
        local landmark = obj.getName()
        players.updateLandmark(player, landmark)
        if isEnter then
            return {loc.get("players." .. player.name, LANG), colors.landmarks[landmark], loc.get("landmarks." .. landmark, LANG)}
        end
    elseif cardType == "Allies" then
        if isEnter then
            local ally = obj.getName()
            if ally == "Witch-King" then
                Player["Red"].showOptionsDialog(loc.get("CHOOSE_ALLY_EFFECT", LANG), {"Quest", "Unit"}, "Quest",
                    function(effect, index)
                        if index == 1 then
                            updateRemainingMoves(player, 1)
                        end
                    end
                )
            end
            local article = LANG == "en" and notes .. " " or ""
            return {colors.cards[cardType], loc.get("players." .. player.name, LANG), article, colors.allies[player.name], ally}
        end
    end
end

function checkPassiveAbilities(player, cardType, guid, isEnter)
    local color = players.getSideColor(player.name)
    local modifier = isEnter and 1 or -1
    for name, effect in pairs(player.passiveEffects[cardType]) do
        if effect.isPresent then
            if name == "Quest" then
                updateRemainingMoves(player, 1 * modifier)
            end
            if isEnter then
                if not LOGGING then return end
                local msg_ = string.format("[%s][b][%s] [/b][-][%s]%s[-]", colors.cards["Green"], loc.get("races." .. effect.race, LANG), colors.cards[cardType], loc.get("effects." .. name, LANG))
                if Player[color] and Player[color].seated then
                    broadcastToColor(msg_, color, "White")
                else
                    printToAll(msg_, "White")
                end
            end
        end
    end
end

function notifyPassiveEffect(playerColor, color, race, effect)
    return true
end

function handleLogging(cardType, cardGuid, logData)
    if not (LOGGING and logData and logger.temp(cardGuid)) then return end

    if cardType ~= "Landmark" and cardType ~= "Allies" then
        logger.print(loc.get("logs.NEW_CARD." .. cardType, LANG), logData)
    else
        logger.broadcast(loc.get("logs.NEW_CARD." .. cardType, LANG), logData)
        sounds.play(cardType == "Allies" and "NewAlly" or cardType)
    end
end

function updateRemainingMoves(player, amount)
    local movesLeft = player.movesLeft + amount
    player.movesLeft = movesLeft
    ui.updateQuestPanel({movesLeft = movesLeft, playerSide = player.name})
end

function onObjectEnterContainer(container, obj)
    if obj.getGUID() ~= players.getNazgulPowerTokenGUID() then return end

    local amount = obj.getQuantity() == -1 and 1 or obj.getQuantity()
    onPowerTokenPlacedNazgul({amount = amount, guid = container.getGUID()})
end

function onObjectLeaveContainer(container, obj)
    if container.getGUID() ~= players.getNazgulPowerTokenGUID() or container.getQuantity() >= 2 then return end

    local amount = obj.getQuantity() == -1 and 1 or obj.getQuantity()
    onPowerTokenRemovedNazgul({amount = amount, guid = container.getGUID()})
end

function setCardsUsed(cards)
    for guid, own in pairs(cards) do
        if own then usedCards[guid] = true end
    end
end

function updateRemainingMoves(player, amount)
    player.movesLeft = math.max(0, player.movesLeft + amount)
    ui.updateQuestPanel({movesLeft = player.movesLeft, playerSide = player.name})
    return player.movesLeft
end

function switchHUDClick(player, name)
    local color = player.color

    if ui.isShown(color) then
        self.UI.setAttribute("HUD", "visibility", ui.hideForColor(color))
        self.UI.setAttribute("switchHUDBtn" .. name, "sprite", "ShowUI")
    else
        self.UI.setAttribute("HUD", "visibility", ui.showForColor(color))
        self.UI.setAttribute("switchHUDBtn" .. name, "sprite", "HideUI")
    end
end

function getSkill(note)
    local skillMap = {A = "Ruse", B = "Strength", C = "Courage", D = "Knowledge", E = "Leadership"}
    local skillLetter = note:sub(1, 1)
    local skillAmount = tonumber(note:sub(2))
    if skillMap[skillLetter] and skillAmount then
        return {name = skillMap[skillLetter], amount = skillAmount}
    else
        return nil
    end
end

function getAlliance(index)
    local raceMap = {"Elves", "Dwarves", "Hobbits", "Humans", "Ents", "Wizards"}
    return raceMap[tonumber(index)]
end

function setChapterCardsLock(bool)
    local zone = getObjectFromGUID(CHAPTER_ZONE)
    if not zone then return end

    for _, obj in ipairs(zone.getObjects()) do
        obj.setLock(bool)
    end
end

function isChapterEmpty()
    local zone = getObjectFromGUID(CHAPTER_ZONE)
    if not zone then return false end

    if #zone.getObjects() == 0 then return true end
    return false
end

function onChat(text)
    if text == "!bot" then
        if game.solo then
            startBotTurn()
        else
            printToAll("Solo mode is not active.", colors["Red"])
        end
    elseif text == "!bot token" then
        bot.debugTakeToken(game.botSide)
    elseif text == "!bot fortpos" then
        bot.debugFortressPos()
    elseif text == "!bot discardpos" then
        bot.debugDiscardPos()
    elseif text == "!bot regions" then
        bot.debugRegions()
    elseif text == "!log" then
        LOGGING = not LOGGING
        Wait.time(function()
            printToAll("Logging is " .. (LOGGING == true and "[FFFFFF]ON[-]" or "[FFFFFF]OFF[-]"), colors["Silver"])
        end, 0.1)
    elseif text == "!solo" then
        setSoloMode({enabled = not game.solo})
        local status = game.solo and "ON" or "OFF"
        broadcastToAll("Solo mode " .. status .. " | Bot: " .. (game.botSide == "Red" and "Sauron" or "Fellowship") .. " | Character: " .. game.botCharacter, colors["Purple"])
    elseif text == "!solo sauron" then
        setSoloMode({enabled = true, botSide = "Red"})
        broadcastToAll("Solo: bot plays Sauron as " .. game.botCharacter, colors["Purple"])
    elseif text == "!solo fellowship" then
        setSoloMode({enabled = true, botSide = "Yellow"})
        broadcastToAll("Solo: bot plays Fellowship as " .. game.botCharacter, colors["Purple"])
    elseif text == "!solo off" then
        setSoloMode({enabled = false})
        broadcastToAll("Solo mode OFF.", colors["Silver"])
    elseif text == "!solo status" then
        local status = game.solo and "ON" or "OFF"
        broadcastToAll("Solo " .. status .. " | Bot: " .. (game.botSide == "Red" and "Sauron" or "Fellowship") .. " | Character: " .. game.botCharacter, colors["Purple"])
    elseif text == "!solo help" then
        broadcastToAll("Commands: !bot | !solo | !solo sauron | !solo fellowship | !solo off | !solo status | !solo <character>", colors["Silver"])
        broadcastToAll("Characters: witch-king | galadriel | tom-bombadil | saruman | elrond | smaug | sauron | gandalf | eowyns-stew", colors["Silver"])
    else
        local charCmd = text:match("^!solo (.+)$")
        if charCmd then
            local nameMap = {
                ["witch-king"]   = "Witch-King",
                ["galadriel"]    = "Galadriel",
                ["tom-bombadil"] = "Tom Bombadil",
                ["saruman"]      = "Saruman",
                ["elrond"]       = "Elrond",
                ["smaug"]        = "Smaug",
                ["sauron"]       = "Sauron",
                ["gandalf"]      = "Gandalf",
                ["eowyns-stew"]  = "Eowyn's Stew",
            }
            local charName = nameMap[charCmd:lower()]
            if charName and bot.getCharacters()[charName] then
                setSoloMode({character = charName})
                broadcastToAll("Solo character set to: " .. charName, colors["Purple"])
            else
                broadcastToAll("Unknown character '" .. charCmd .. "'. Type !solo help for a list.", colors["Red"])
            end
        end
    end
end

function assignPlayerColor(player)
    if #availableColors == 0 then return end
    local color = table.remove(availableColors, 1)
    player.changeColor(color)
end

function onPlayerConnect(player)
    assignPlayerColor(player)
end

function onPlayerDisconnect(player)
    local color = player.color
    if not table.contain({"Brown", "Red"}, color) then return end
    table.insert(availableColors, player.color)
end

function onPlayerAction(player, action, targets)
    --if action ~= Player.Action.PickUp or not targets then return end
    if not targets then return end

    local playerColor = player.color

    if playerColor == players.getSideColor("Fellowship") then
        for _, obj in ipairs(targets) do
            local isBlockedTarget = obj and (obj.memo == "Landmark" or obj.memo == "Alliance") and obj.getVar("blocked")
            local isLockedPowerToken = obj and obj.getGMNotes() == "Power Token" and obj.getVar("lockTarget")

            if isBlockedTarget or isLockedPowerToken then
                printToColor(loc.get("DENIED"), playerColor, colors["Red"])
                return false
            end
        end

        return
    end

    if playerColor ~= players.getSideColor("Sauron") then return end

    local nazgulPowerTokenGUID = players.getNazgulPowerTokenGUID()
    for _, obj in ipairs(targets) do
        if obj and obj.getGUID() == nazgulPowerTokenGUID then
            printToColor(loc.get("DENIED"), playerColor, colors["Red"])
            return false
        end
    end
end

function onScriptingButtonDown(index)
    if index == 9 then
		for land, color in pairs(colors.landmarks) do
            broadcastToAll("[" .. color .. "]" .. land, "White")
        end
    elseif index == 5 then
        local i = 0
        print("[INFO] [i] Taking out alliance tokens...[/i]", colors["Silver"])
        for _, race in pairs(alliances) do
            local bag = getObjectFromGUID(race.bag)
            for _, obj in ipairs(bag.getObjects()) do
                local token = bag.takeObject({position = {-42 + (i * 2.5), 2, 24.3}, rotation = {0, 180, 0}})
                table.insert(race.abils, token)
            end
            i = i + 1
        end
    elseif index == 6 then
        print("[INFO] [i] Putting all alliance tokens back...[/i]", colors["Silver"])
        for _, race in pairs(alliances) do
            local bag = getObjectFromGUID(race.bag)
            for _, abil in pairs(race.abils) do
                bag.putObject(abil)
            end
        end
    end
end

function getClosestSnapPoint(args)
    local snapPoints = args.snapPoints or {}
    local localPos = args.localPos
    local closestDistance = args.maxDistance or math.huge

    local closestSnapPoint = nil

    for _, snapPoint in ipairs(snapPoints) do
        local snapPos = Vector(snapPoint.position)
        local dist = Vector.distance(snapPos, localPos)
        log("Distance to snap point: " .. dist)
        if dist < closestDistance then
            closestSnapPoint = snapPoint
            closestDistance = dist
        end
    end

    return closestSnapPoint
end

function getNazgulPowerTokenGUID() -- wrapper function to avoid circular dependency
    return players.getNazgulPowerTokenGUID()
end

function sendStats(comment)
    local headers = {
        ["Content-Type"] = "application/json",
        Accept = "text/plain",
    }

    local playerData = {}
    for color, player in pairs(players) do
        table.insert(playerData, {
            name = Player[color].steam_name,
            score = math.floor(player.score / 14 * 100),
            coins = players.getCoinCount(player),
            regions = players.getRegionsCount(player),
            races = players.getRacesCount(player),
			landmarks = players.getLandmarks(player)
        })
    end

    local stats = {
        winner = game.winner,
        condition = game.condition,
        chapter = ROMAN[game.chapterCount],
        allies = game.allies,
        shire = game.shire,
        grond = game.grond,
        playerData = playerData,
        comment = comment
    }
    local body = JSON.encode(stats)
    local function postRequest()
        WebRequest.custom(WEB_REQUEST_URL, 'POST', true, body, headers, function(request)
            if request.is_error then
                printToAll("Request failed: " .. request.error, colors["Red"])
                return
            end

            local contentType = request.getResponseHeader("Content-Type") or ""
            if contentType ~= "text/plain" and not contentType:match("^text/plain;") then
                printToAll("Unexpected content type: " .. contentType, colors["Red"])
                return
            end
        end)

        setChapterCardsLock(false)
        broadcastToAll(loc.get("STATS_SENT", LANG), colors["Light Green"])
    end
    postRequest()
end

function string.normalize(str)
    if str == nil then return "" end
    str = str:gsub("[‘’´`]", "'")   -- Replace curly apostrophes and accents with straight '
    str = str:gsub("[“”]", '"')     -- Replace curly quotes with straight "
    return str
end

function table.contain(t, value)
    for _, v in ipairs(t) do
        if v == value then
            return true
        end
    end
    return false
end

function toBoolean(str)
    local map = {["true"] = true, ["false"] = false}
    return map[str]
end

function wait(seconds)
    local start = os.time()
    while os.time() - start < seconds do
        coroutine.yield()
    end
end

