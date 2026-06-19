-- Bundled by luabundle {"version":"1.7.0"}
local __bundle_require, __bundle_loaded, __bundle_register, __bundle_modules = (function(superRequire)
	local loadingPlaceholder = {[{}] = true}

	local register
	local modules = {}

	local require
	local loaded = {}

	register = function(name, body)
		if not modules[name] then
			modules[name] = body
		end
	end

	require = function(name)
		local loadedModule = loaded[name]

		if loadedModule then
			if loadedModule == loadingPlaceholder then
				return nil
			end
		else
			if not modules[name] then
				if not superRequire then
					local identifier = type(name) == 'string' and '\"' .. name .. '\"' or tostring(name)
					error('Tried to require ' .. identifier .. ', but no such module has been registered')
				else
					return superRequire(name)
				end
			end

			loaded[name] = loadingPlaceholder
			loadedModule = modules[name](require, loaded, register, modules)
			loaded[name] = loadedModule
		end

		return loadedModule
	end

	return require, loaded, register, modules
end)(nil)
__bundle_register("__root", function(require, _LOADED, __bundle_register, __bundle_modules)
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


end)
__bundle_register("bot", function(require, _LOADED, __bundle_register, __bundle_modules)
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
    local oppSide = (players[botSide].name == "Sauron") and "Fellowship" or "Sauron"
    local oppPlayer = players[oppSide]
    if oppPlayer then
        players.removeCoins(oppPlayer, n)
        msg("  → removed " .. n .. " coin(s) from player", CARD_COLORS.Purple)
    end
end

local function removePlayerUnit(botSide)
    local regions = getRegionData(botSide)
    local oppName = (players[botSide].name == "Sauron") and "Fellowship" or "Sauron"

    local function adjToBotUnit(regionName)
        for _, adj in ipairs(REGION_ADJ[regionName] or {}) do
            for _, r in ipairs(regions) do
                if r.name == adj and r.botU > 0 then return true end
            end
        end
        return false
    end

    local target = nil
    for _, r in ipairs(regions) do
        if r.playerU == 1 and not r.playerFort then target = r; break end
    end
    if not target then
        for _, r in ipairs(regions) do
            if r.playerU > 0 and not r.playerFort and adjToBotUnit(r.name) then target = r; break end
        end
    end
    if not target then
        for _, r in ipairs(regions) do
            if r.playerU == 1 and r.playerFort then target = r; break end
        end
    end
    if not target then
        for _, r in ipairs(regions) do
            if r.playerU > 0 and adjToBotUnit(r.name) then target = r; break end
        end
    end
    if not target then
        local candidates = {}
        for _, r in ipairs(regions) do
            if r.playerU > 0 then table.insert(candidates, r) end
        end
        if #candidates > 0 then
            target = candidates[math.random(#candidates)]
            msg("  → no priority match — roll die → " .. rc(target.name))
        end
    end

    if not target then msg("  (no player units to remove)"); return end

    local zoneGuid = REGION_BY_NAME[target.name]
    local zone = zoneGuid and getObjectFromGUID(zoneGuid)
    if zone then
        for _, obj in ipairs(zone.getObjects()) do
            if obj.hasTag("Unit") and obj.hasTag(oppName) then
                msg("  → removed player unit from " .. rc(target.name), CARD_COLORS.Placement)
                obj.destruct()
                return
            end
        end
    end
    msg("  (unit object not found in " .. rc(target.name) .. ")")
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
    if data.unitRemove and data.unitRemove > 0 then
        for _ = 1, data.unitRemove do removePlayerUnit(botSide) end
    end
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

end)
__bundle_register("alliances", function(require, _LOADED, __bundle_register, __bundle_modules)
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
end)
__bundle_register("colors", function(require, _LOADED, __bundle_register, __bundle_modules)
--- Color definitions for the game including UI colors, card colors, region colors, landmarks, and skills
-- This table contains all the color constants used throughout the game for consistency
colors = {
    ["Yellow"] = Color.new(1, 206 /255, 0),
    ["Red"] = Color.new(1, 49 /255, 49 /255),
    ["Light Red"] = Color.new(1, 71 /255, 77 /255),
    ["Blue"] = Color.new(94 /255, 128 /255, 242 /255),
    ["Green"] = Color.new(80 /255, 200 /255, 120 /255),
    ["Light Green"] = Color.new(128 /255, 237 /255, 128 /255),
    ["Purple"] = Color.new(206 /255, 128 /255, 1),
    ["Pink"] = Color.new(1, 105 /255, 180 /255),
    ["Golden"] = Color.new(255 /255, 179 /255, 39 /255),
    ["Silver"] = Color.new(220 /255, 220 /255, 220 /255),
    ["Gray"] = Color.new(160 /255, 160 /255, 160 /255),
    ["Brown"] = Color.new(101 /255, 67 /255, 33 /255),
    ["Black"] = "Black",
    cards = {
        ["Skill"] = "DCDCDC", --"DBD6CE",
        ["Red"] = "F44B42",
        ["Blue"] = "598FE0",
        ["Yellow"] = "FFCE00",
        ["Green"] = "79CE58", --"77CC5F",
        ["Landmark"] = "EAE5DC",
        ["Allies"] = "72A0EA",
    },
    regions = {
        ["Lindon"] = "5FAAB2",
        ["Arnor"] = "444444",
        ["Rhovanion"] = "6CAC59",
        ["Rohan"] = "376628",
        ["Gondor"] = "32509B",
        ["Enedwaith"] = "A92F3C",
        ["Mordor"] = "B83526",
    },
    landmarks = {
        ["Barad-Dûr"] = "DB4032",
        ["Helm’s Deep"] = "6786D2",
        ["Isengard"] = "5D6D7E",
        ["Bree"] = "63D869",
        ["Erebor"] = "3498DB",
        ["Minas Tirith"] = "F39C12",
        ["Grey Havens"] = "F1C40F",
        ["The Shire"] = "27AE60",
        ["Grond"] = "34495E"
    },
    skills = {
        ["Ruse"] = "606060",
        ["Strength"] = "26AEF2",
        ["Courage"] = "E84022",
        ["Knowledge"] = "00CE6A",
        ["Leadership"] = "CC4BBA"
    },
    allies = {
        ["Sauron"] = "EE1D23",
        ["Fellowship"] = "FDE803"
    }
}

-- Function to get a color by name
function colors.getColor(name)
    return colors[name]
end

-- Function to blend two colors
function colors.blend(color1, color2, ratio)
    local r = color1.r * (1 - ratio) + color2.r * ratio
    local g = color1.g * (1 - ratio) + color2.g * ratio
    local b = color1.b * (1 - ratio) + color2.b * ratio
    return Color.new(r, g, b)
end

-- Function to lighten a color
function colors.lighten(color, amount)
    local r = math.min(color.r + amount, 1)
    local g = math.min(color.g + amount, 1)
    local b = math.min(color.b + amount, 1)
    return Color.new(r, g, b)
end

-- Function to darken a color
function colors.darken(color, amount)
    local r = math.max(color.r - amount, 0)
    local g = math.max(color.g - amount, 0)
    local b = math.max(color.b - amount, 0)
    return Color.new(r, g, b)
end

return colors
end)
__bundle_register("players", function(require, _LOADED, __bundle_register, __bundle_modules)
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

end)
__bundle_register("localization", function(require, _LOADED, __bundle_register, __bundle_modules)
-- Localization system for Lord of the Rings Duel mod
-- To add a new language, simply add a new language code key with translated strings
-- Current supported languages: English, Ukrainian, German, French, Spanish, Polish, Italian, Dutch, Japanese, Korean
-- 
-- Usage: localization[LANG].KEY or localization[LANG].NESTED.KEY
-- String formatting: Use string.format() for variables like %s, %d

local availableLanguages = {"en", "ua", "de", "fr", "es", "pl", "it", "nl", "ja", "ko"}

local localization = {
    -- Default language (fallback)
    default = "en",

    -- English translations
    ["en"] = {
        CHAPTER_BEGINS = "Chapter %s begins!",
        PLAYER_TURN = "%s's turn",
        VICTORY = {
            ["conquering"] = "%s wins by conquering Middle-earth!",
            ["quest"] = "%s wins by completing the Quest of the Ring!",
            ["support"] = "%s wins by rallying the support of 6 different Races!",
            ["finished"] = "%s wins by controlling more regions!"
        },
        BATTLE_WIN = "%s wins the battle for [b]%s[/b]!",
        BATTLE_DRAW = "Mutual annihilation in [b]%s[/b]!",
        GAME_OVER = "Game over!",
        TIE_GAME = "It's a tie!",
        SESSION_RESTORED = "🛈 Previous session restored!",
        STATS_SENT = "Game stats successfully sent!",
        QUEST_ADVANCE = "%s advances on the Quest of the Ring",
        QUEST_ALERT = "Advance [b]%d[/b] space(s) on the Quest of the Ring!",
        BUILD_FORTRESS = "%s has built a fortress in [b]%s[/b]",
        CONFLICT_WARNING = "There are unresolved conflicts in Middle-earth!",
        CHOOSE_ALLY_EFFECT = "Choose an Ally effect to activate:",
        LANDMARK_BLOCKED = "Sauron bars the way to [%s]%s[-]!",
        ALLIANCE_BLOCKED = "[%s]Sauron cuts off aid from the [b]%s[/b]![-]",
        SAURON_SCORE_LOCKED = "[%s]Tom Bombadil delays the Nazgûl by [b][%s]%s[-][/b] step(s)![-]",
        CANT_GO_THROUGH_POUCHES = "✖ You can't search other players' pouches!",
        CANT_APPLY_POWER_ON_YOURSELF = "✖ You can't use this power on yourself!",
        CANT_USE_POWER = "✖ You can't use this power here!",
        DENIED = "Denied!",
        LANGUAGE = "Language",
        LANG_CHANGED = "✔ Language changed to English",
        PROMO_TILES = "Promo Tiles",
        EXPANSIONS = "Expansions",
        GAME_MODE = "Game Mode",
        CHARACTER = "Choose Character",
        ALLIES = "Allies",
        CONFIRM = "Confirm",
        START_GAME = "Start Chapter I",
        END_TURN = "End Turn",
        LEADERBOARD = "Leaderboard",
        SEND_STATS = "Send Stats",
        COMMENT = "Optional comment",
        NO_THANKS = "No, thanks",
        RULES = "Rules",
        ALLIES_RULES = "Allies Rules",
        ALLIES_SHEET = {
            ["Fellowship"] = "Fellowship Allies",
            ["Sauron"] = "Sauron Allies"
        },
        HELPSHEET = "Helpsheet",
        RACE_EFFECTS = "Race Effects",
        LOG = "LOG",
        players = {
            ["Fellowship"] = "Fellowship",
            ["Sauron"] = "Sauron"
        },
        skills = {
            ["Ruse"] = "Ruse",
            ["Strength"] = "Strength",
            ["Courage"] = "Courage",
            ["Knowledge"] = "Knowledge",
            ["Leadership"] = "Leadership",
        },
        landmarks = {
            ["Barad-Dûr"] = "Barad-Dûr",
            ["Helm’s Deep"] = "Helm’s Deep",
            ["Isengard"] = "Isengard",
            ["Bree"] = "Bree",
            ["Erebor"] = "Erebor",
            ["Minas Tirith"] = "Minas Tirith",
            ["Grey Havens"] = "Grey Havens",
            ["The Shire"] = "The Shire",
            ["Grond"] = "Grond",
        },
        regions = {
            ["Lindon"] = "Lindon",
            ["Arnor"] = "Arnor",
            ["Rhovanion"] = "Rhovanion",
            ["Rohan"] = "Rohan",
            ["Gondor"] = "Gondor",
            ["Enedwaith"] = "Enedwaith",
            ["Mordor"] = "Mordor",
        },
        races = {
            ["Elves"] = "Elves",
            ["Dwarves"] = "Dwarves",
            ["Hobbits"] = "Hobbits",
            ["Humans"] = "Humans",
            ["Ents"] = "Ents",
            ["Wizards"] = "Wizards",
        },
        coins = {
            ["gain"] = {PLURAL = "%s has gained %d Coins", SINGULAR = "%s has gained 1 Coin"},
            ["spend"] = {PLURAL = "%s has spent %d Coins", SINGULAR = "%s has spent 1 Coin"}
        },
        settings = {
            ["sfx"] = "SFX"
        },
        logs = {
            NEW_CARD = {
                ["Skill"] = "[%s]%s gains the [%s]%s[-] skill[-]",
                ["Green"] = "[%s]%s wins the support of the [b]%s[/b][-]",
                ["Landmark"] = "%s has acquired [%s][b]%s[/b][-]",
                ["Allies"] = "[%s]%s calls upon %s[b][%s]%s[-][/b]![-]"
            },
        },
        effects = {
            ["Turn"] = "Take another turn after finishing this one",
            ["Coin"] = "Take 1 Coin from the reserve",
            ["NewUnit"] = "Place 1 Unit in any region",
            ["DestroyFortress"] = "Remove 1 enemy Fortress from any region and return it to your opponent",
            ["AnyRegion"] = "Place all the indicated Units in a single region of your choice",
            ["NoCost"] = "Ignore the additional Coin cost",
            ["Movements"] = "Complete 2 movements on the central board",
            ["AddUnit"] = "Place 1 additional Unit in the chosen region",
            ["Quest"] = "Move your character 1 space on the Quest of the Ring track"
        },
        sources = {
            HELPSHEET = {"https://i.imgur.com/99OBJbN.jpeg", "https://i.imgur.com/AZKBFLH.jpeg"},
            ALLIES_SHEET = {
                ["Fellowship"] = {
                    "https://i.imgur.com/dRF2267.jpeg",
                    "https://i.imgur.com/MuwrTVK.jpeg",
                    "https://i.imgur.com/nMsgfg6.jpeg",
                    "https://i.imgur.com/lqMNUJP.jpeg"
                },
                ["Sauron"] = {
                    "https://i.imgur.com/gJ1AOXP.jpeg",
                    "https://i.imgur.com/DXypy0I.jpeg",
                    "https://i.imgur.com/QHiS1xV.jpeg",
                    "https://i.imgur.com/K4ZDOFc.jpeg",
                }
                },
            RULES = "https://cdn.svc.asmodee.net/production-rprod/storage/games/7-wonders-LOTR/rules/7dume-en01-rules-1725540544zdnes.pdf",
            ALLIES_RULES = "https://cdn.svc.asmodee.net/production-rprod/storage/games/7-wonders-LOTR/allies/rules/7dume-fp-en01-rules-1759150492Ulyip.pdf",
        }
    },
    -- Ukrainian translations (ua)
    ["ua"] = {
        CHAPTER_BEGINS = "Розпочинається глава %s!",
        PLAYER_TURN = "%s починає свiй хiд",
        VICTORY = {
            ["conquering"] = "%s перемагає, підкоривши Середзем'я!",
            ["quest"] = "%s перемагає, завершивши Похід Персня!",
            ["support"] = "%s перемагає, заручившись підтримкою 6 різних народів!",
            ["finished"] = "%s перемагає, контролюючи більше регіонів!"
        },
        BATTLE_WIN = "%s перемагає в битвi за [b]%s[/b]!",
        BATTLE_DRAW = "Взаємне знищення в [b]%s[/b]!",
        GAME_OVER = "Гра закiнчена!",
        TIE_GAME = "Нiчия!",
        SESSION_RESTORED = "Попередня сесiя вiдновлена!",
        STATS_SENT = "Статистика гри успiшно надiслана!",
        QUEST_ADVANCE = "%s просувається треком Походу Персня",
        QUEST_ALERT = "Просуньтеся на [b]%d[/b] поділку(и) треком Походу Персня!",
        BUILD_FORTRESS = "%s будує фортецю в [b]%s[/b]",
        CONFLICT_WARNING = "У Середзем'ї є невирiшенi конфлiкти!",
        CHOOSE_ALLY_EFFECT = "Виберiть ефект союзника для активацiї:",
        LANDMARK_BLOCKED = "Саурон перегородив шлях до [%s]%s[-]!",
        ALLIANCE_BLOCKED = "[%s]Саурон відтинає допомогу [b]%s[/b]![-]",
        SAURON_SCORE_LOCKED = "[%s]Том Бомбадил затримує Назґула на [b][%s]%s[-][/b] крок(и)![-]",
        CANT_GO_THROUGH_POUCHES = "✖ Не можна ритися в чужих мiшечках!",
        CANT_APPLY_POWER_ON_YOURSELF = "✖ Ви не можете застосувати цю силу до себе!",
        CANT_USE_POWER = "✖ Ви не можете використовувати цю силу тут!",
        DENIED = "Вiдмовлено!",
        LANGUAGE = "Мова",
        LANG_CHANGED = "✔ Вибрана українська мова",
        PROMO_TILES = "Промо-тайли",
        EXPANSIONS = "Доповнення",
        ALLIES = "Союзники",
        CONFIRM = "Пiдтвердити",
        START_GAME = "Почати роздiл I",
        END_TURN = "Завершити хiд",
        LEADERBOARD = "Таблиця лiдерiв",
        SEND_STATS = "Надiслати статистику",
        COMMENT = "Опцiональний коментар",
        NO_THANKS = "Нi, дякую",
        RULES = "Правила",
        ALLIES_RULES = "Правила Союзникiв (EN)",
        ALLIES_SHEET = {
            ["Fellowship"] = "Союзники Братства",
            ["Sauron"] = "Союзники Саурона"
        },
        HELPSHEET = "Пам'ятка гравця",
        RACE_EFFECTS = "Ефекти народiв",
        LOG = "ЛОГ",
        players = {
            ["Fellowship"] = "Братство",
            ["Sauron"] = "Саурон"
        },
        skills = {
            ["Ruse"] = "Хитрiсть",
            ["Strength"] = "Сила",
            ["Courage"] = "Смiливiсть",
            ["Knowledge"] = "Знання",
            ["Leadership"] = "Лiдерство"
        },
        landmarks = {
            ["Barad-Dûr"] = "Барад-Дўр",
            ["Helm’s Deep"] = "Гельмiв Яр",
            ["Isengard"] = "Iсенґард",
            ["Bree"] = "Брi",
            ["Erebor"] = "Еребор",
            ["Minas Tirith"] = "Мiнас-Тiрiт",
            ["Grey Havens"] = "Сiрi Гаванi​​",
            ["The Shire"] = "Шир",
            ["Grond"] = "Гронд"
        },
        regions = {
            ["Lindon"] = "Лiндон",
            ["Arnor"] = "Арнор",
            ["Rhovanion"] = "Рованiон",
            ["Rohan"] = "Роган",
            ["Gondor"] = "Ґондор",
            ["Enedwaith"] = "Енедвайт",
            ["Mordor"] = "Мордор",
        },
        races = {
            ["Elves"] = "Ельфи",
            ["Dwarves"] = "Ґноми",
            ["Hobbits"] = "Гобiти",
            ["Humans"] = "Люди",
            ["Ents"] = "Енти",
            ["Wizards"] = "Чарiвники"
        },
        coins = {
            ["gain"] = {PLURAL = "%s отримує %d монет(и)", SINGULAR = "%s отримує 1 монету"},
            ["spend"] = {PLURAL = "%s витрачає %d монет(и)", SINGULAR = "%s витрачає 1 монету"}
        },
        settings = {
            ["sfx"] = "Звуки"
        },
        logs = {
            NEW_CARD = {
                ["Skill"] = "[%s]%s отримує умiння [%s]%s[-]",
                ["Green"] = "[%s]%s заручається пiдтримкою [b]%s[/b][-]",
                ["Landmark"] = "%s володiє регiоном [%s][b]%s[/b][-]",
                ["Allies"] = "[%s]%s закликає %s[b][%s]%s[-][/b]![-]"
            },
        },
        effects = {
            ["Turn"] = "Завершивши цей хiд, зробiть iще один",
            ["Coin"] = "Вiзьмiть 1 монету з резерву",
            ["NewUnit"] = "Розмiстiть 1 воїна у будь-якому регiонi",
            ["DestroyFortress"] = "Приберiть 1 ворожу фортецю з будь-якого регiону та повернiть її супернику",
            ["AnyRegion"] = "Розмiстiть усiх указаних воїнiв в 1 вибраному регiонi",
            ["NoCost"] = "Ігноруйте додаткову вартiсть у монетах",
            ["Movements"] = "Виконайте 2 перемiщення на центральному полi",
            ["AddUnit"] = "Розмiстiть 1 додаткового воїна у вибраному регiонi",
            ["Quest"] = "Перемiстiть свого персонажа на 1 подiлку треком Походу Персня"
        },
        sources = {
            HELPSHEET = {"https://i.imgur.com/ae7R4Xu.jpeg", "https://i.imgur.com/QIh1zVu.jpeg"},
            ALLIES_SHEET = {
                ["Fellowship"] = {
                    "https://i.imgur.com/dRF2267.jpeg",
                    "https://i.imgur.com/MuwrTVK.jpeg",
                    "https://i.imgur.com/nMsgfg6.jpeg",
                    "https://i.imgur.com/lqMNUJP.jpeg"},
                ["Sauron"] = {
                    "https://i.imgur.com/gJ1AOXP.jpeg",
                    "https://i.imgur.com/DXypy0I.jpeg",
                    "https://i.imgur.com/QHiS1xV.jpeg",
                    "https://i.imgur.com/K4ZDOFc.jpeg",
                }
                },
            RULES = "https://drive.usercontent.google.com/u/0/uc?id=1NS910tQB2xqIVlsiruEi8NBPRBXVXEJ-&export=download",
            ALLIES_RULES = "https://cdn.svc.asmodee.net/production-rprod/storage/games/7-wonders-LOTR/allies/rules/7dume-fp-en01-rules-1759150492Ulyip.pdf"
        }
    },
    -- German translations (de)
    ["de"] = {
        CHAPTER_BEGINS = "Kapitel %s beginnt!",
        PLAYER_TURN = "%s ist am Zug",
        VICTORY = {
            ["conquering"] = "%s gewinnt durch die Vorherrschaft in Mittelerde!",
            ["quest"] = "%s gewinnt durch das Erfüllen des Schicksals des Rings!",
            ["support"] = "%s gewinnt durch die Unterstützung von 6 verschiedenen Völkern!",
            ["finished"] = "%s gewinnt durch Präsenz in mehr Regionen!"
        },
        BATTLE_WIN = "%s gewinnt die Schlacht um [b]%s[/b]!",
        BATTLE_DRAW = "Gegenseitige Vernichtung in [b]%s[/b]!",
        GAME_OVER = "Spiel beendet!",
        TIE_GAME = "Unentschieden!",
        SESSION_RESTORED = "Vorherige Sitzung wiederhergestellt!",
        STATS_SENT = "Spielstatistiken erfolgreich gesendet!",
        QUEST_ADVANCE = "%s schreitet auf dem Schicksal des Rings voran",
        QUEST_ALERT = "Rücke [b]%d[/b] Feld(er) auf der Ringleiste vor!",
        BUILD_FORTRESS = "%s hat eine Festung in [b]%s[/b] gebaut",
        CONFLICT_WARNING = "Es gibt ungelöste Konflikte in Mittelerde!",
        CHOOSE_ALLY_EFFECT = "Wähle einen Verbündeteneffekt aus:",
        LANDMARK_BLOCKED = "Sauron versperrt den Weg zu [%s]%s[-]!",
        ALLIANCE_BLOCKED = "[%s]Sauron kappt die Hilfe der [b]%s[/b]![-]",
        SAURON_SCORE_LOCKED = "[%s]Tom Bombadil hält den Nazgûl um [b][%s]%s[-][/b] Schritt(e) auf![-]",
        CANT_GO_THROUGH_POUCHES = "✖ Du kannst nicht durch die Beutel anderer gehen!",
        CANT_APPLY_POWER_ON_YOURSELF = "✖ Du kannst diese Kraft nicht auf dich selbst anwenden!",
        CANT_USE_POWER = "✖ Du kannst diese Kraft hier nicht verwenden!",
        DENIED = "Abgelehnt!",
        LANGUAGE = "Sprache",
        LANG_CHANGED = "✔ Sprache auf Deutsch geändert",
        PROMO_TILES = "Promo-Plättchen",
        EXPANSIONS = "Erweiterungen",
        ALLIES = "Verbündete",
        CONFIRM = "Bestätigen",
        START_GAME = "Kapitel I starten",
        END_TURN = "Zug beenden",
        LEADERBOARD = "Bestenliste",
        SEND_STATS = "Statistiken senden",
        COMMENT = "Optionaler Kommentar",
        NO_THANKS = "Nein, danke",
        RULES = "Regeln",
        ALLIES_RULES = "Verbündete Regeln",
        ALLIES_SHEET = {
            ["Fellowship"] = "Verbündete der Gemeinschaft",
            ["Sauron"] = "Verbündete von Sauron"
        },
        HELPSHEET = "Hilfekarte",
        RACE_EFFECTS = "Völkereffekte",
        LOG = "PROTOKOLL",
        players = {
            ["Fellowship"] = "Gemeinschaft",
            ["Sauron"] = "Sauron"
        },
        skills = {
            ["Ruse"] = "List",
            ["Strength"] = "Stärke",
            ["Courage"] = "Mut",
            ["Knowledge"] = "Wissen",
            ["Leadership"] = "Führung"
        },
        landmarks = {
            ["Barad-Dûr"] = "Barad-Dûr",
            ["Helm's Deep"] = "Helms Klamm",
            ["Isengard"] = "Isengard",
            ["Bree"] = "Bree",
            ["Erebor"] = "Erebor",
            ["Minas Tirith"] = "Minas Tirith",
            ["Grey Havens"] = "Graue Anfurten",
            ["The Shire"] = "Das Auenland",
            ["Grond"] = "Grond"
        },
        regions = {
            ["Lindon"] = "Lindon",
            ["Arnor"] = "Arnor",
            ["Rhovanion"] = "Rhovanion",
            ["Rohan"] = "Rohan",
            ["Gondor"] = "Gondor",
            ["Enedwaith"] = "Enedwaith",
            ["Mordor"] = "Mordor"
        },
        races = {
            ["Elves"] = "Elben",
            ["Dwarves"] = "Zwerge",
            ["Hobbits"] = "Hobbits",
            ["Humans"] = "Menschen",
            ["Ents"] = "Ents",
            ["Wizards"] = "Zauberer"
        },
        coins = {
            ["gain"] = {PLURAL = "%s hat %d Münzen erhalten", SINGULAR = "%s hat 1 Münze erhalten"},
            ["spend"] = {PLURAL = "%s hat %d Münzen ausgegeben", SINGULAR = "%s hat 1 Münze ausgegeben"}
        },
        settings = {
            ["sfx"] = "Sounds"
        },
        logs = {
            NEW_CARD = {
                ["Skill"] = "[%s]%s erhält die Fähigkeit [%s]%s[-][-]",
                ["Green"] = "[%s]%s gewinnt die Unterstützung der [b]%s[/b][-]",
                ["Landmark"] = "%s besitzt [%s][b]%s[/b][-]",
                ["Allies"] = "[%s]%s ruft %s[b][%s]%s[-][/b]![-]"
            },
        },
        effects = {
            ["Turn"] = "Führe nach diesem Zug einen weiteren aus",
            ["Coin"] = "Nimm 1 Münze aus dem Vorrat",
            ["NewUnit"] = "Platziere 1 Einheit in einer beliebigen Region",
            ["DestroyFortress"] = "Entferne 1 gegnerische Festung aus einem Gebiet deiner Wahl und gib sie deinem Gegenüber zurück",
            ["AnyRegion"] = "Platziere alle betroffenen Einheiten in einer der 7 Regionen",
            ["NoCost"] = "Ignoriere die zusätzlichen Münzkosten",
            ["Movements"] = "Führe 2 Bewegungen auf dem Spielplan aus",
            ["AddUnit"] = "Platziere 1 zusätzliche Einheit in der gewählten Region",
            ["Quest"] = "Rücke mit deiner Figur auf der Ringleiste 1 Feld vor"
        },
        sources = {
            HELPSHEET = {"https://i.imgur.com/G6RPr5E.jpeg", "https://i.imgur.com/yjkaTKh.jpeg"},
            ALLIES_SHEET = {
                ["Fellowship"] = {
                    "https://i.imgur.com/sIXObnf.jpeg",
                    "https://i.imgur.com/G6ZnOmS.jpeg",
                    "https://i.imgur.com/LgyBeGa.jpeg",
                    "https://i.imgur.com/lbSbkDa.jpeg"
                },
                ["Sauron"] = {
                    "https://i.imgur.com/Fsrnunc.jpeg",
                    "https://i.imgur.com/RX2AQ9N.jpeg",
                    "https://i.imgur.com/aIHjuKl.jpeg",
                    "https://i.imgur.com/NzaZi0y.jpeg"
                }
            },
            RULES = "https://cdn.svc.asmodee.net/production-rprod/storage/games/7-wonders-LOTR/rules/7dume-de01-rules-1725540543UuvnK.pdf",
            ALLIES_RULES = "https://cdn.svc.asmodee.net/production-rprod/storage/games/7-wonders-LOTR/allies/rules/7dume-fp-de01-rules-1759150489wbtNG.pdf"
        }
    },
    -- French translations (fr)
    ["fr"] = {
        CHAPTER_BEGINS = "Le chapitre %s commence !",
        PLAYER_TURN = "Tour de %s",
        VICTORY = {
            ["conquering"] = "%s gagne en conquérant la Terre du Milieu !",
            ["quest"] = "%s gagne en accomplissant la Quête de l'Anneau !",
            ["support"] = "%s gagne en ralliant le soutien de 6 Peuples différents !",
            ["finished"] = "%s gagne en contrôlant plus de régions !"
        },
        BATTLE_WIN = "%s gagne la bataille pour [b]%s[/b] !",
        BATTLE_DRAW = "Annihilation mutuelle à [b]%s[/b] !",
        GAME_OVER = "Fin de partie !",
        TIE_GAME = "Match nul !",
        SESSION_RESTORED = "Session précédente restaurée !",
        STATS_SENT = "Statistiques de jeu envoyées avec succès !",
        QUEST_ADVANCE = "%s avance sur la Quête de l'Anneau",
        QUEST_ALERT = "Avancez de [b]%d[/b] case(s) sur la piste de la Quête de l'Anneau !",
        BUILD_FORTRESS = "%s a construit une forteresse à [b]%s[/b]",
        CONFLICT_WARNING = "Il y a des conflits non résolus en Terre du Milieu !",
        CHOOSE_ALLY_EFFECT = "Choisissez l'effet d'Allié à activer :",
        LANDMARK_BLOCKED = "Sauron barre le chemin vers [%s]%s[-] !",
        ALLIANCE_BLOCKED = "[%s]Sauron coupe l'aide de [b]%s[/b] ![-]",
        SAURON_SCORE_LOCKED = "[%s]Tom Bombadil retarde le Nazgûl de [b][%s]%s[-][/b] case(s) ![-]",
        CANT_GO_THROUGH_POUCHES = "✖ Vous ne pouvez pas fouiller dans les bourses des autres !",
        CANT_APPLY_POWER_ON_YOURSELF = "✖ Vous ne pouvez pas appliquer ce pouvoir sur vous-même !",
        CANT_USE_POWER = "✖ Vous ne pouvez pas utiliser ce pouvoir ici !",
        DENIED = "Refusé !",
        LANGUAGE = "Langue",
        LANG_CHANGED = "✔ Langue changée en français",
        PROMO_TILES = "Tuiles Promo",
        EXPANSIONS = "Extensions",
        ALLIES = "Alliés",
        CONFIRM = "Confirmer",
        START_GAME = "Commencer le Chapitre I",
        END_TURN = "Finir le Tour",
        LEADERBOARD = "Classement",
        SEND_STATS = "Envoyer les Stats",
        COMMENT = "Commentaire optionnel",
        NO_THANKS = "Non merci",
        RULES = "Règles",
        ALLIES_RULES = "Règles des Alliés",
        ALLIES_SHEET = {
            ["Fellowship"] = "Alliés de la Communauté",
            ["Sauron"] = "Alliés de Sauron"
        },
        HELPSHEET = "Aide-mémoire",
        RACE_EFFECTS = "Effets des Peuples",
        LOG = "JOURNAL",
        players = {
            ["Fellowship"] = "Communauté",
            ["Sauron"] = "Sauron"
        },
        skills = {
            ["Ruse"] = "Ruse",
            ["Strength"] = "Force",
            ["Courage"] = "Courage",
            ["Knowledge"] = "Savoir",
            ["Leadership"] = "Commandement"
        },
        landmarks = {
            ["Barad-Dûr"] = "Barad-Dûr",
            ["Helm's Deep"] = "Gouffre de Helm",
            ["Isengard"] = "Isengard",
            ["Bree"] = "Bree",
            ["Erebor"] = "Erebor",
            ["Minas Tirith"] = "Minas Tirith",
            ["Grey Havens"] = "Havres Gris",
            ["The Shire"] = "La Comté",
            ["Grond"] = "Grond"
        },
        regions = {
            ["Lindon"] = "Lindon",
            ["Arnor"] = "Arnor",
            ["Rhovanion"] = "Rhovanion",
            ["Rohan"] = "Rohan",
            ["Gondor"] = "Gondor",
            ["Enedwaith"] = "Enedwaith",
            ["Mordor"] = "Mordor"
        },
        races = {
            ["Elves"] = "Elfes",
            ["Dwarves"] = "Nains",
            ["Hobbits"] = "Hobbits",
            ["Humans"] = "Humains",
            ["Ents"] = "Ents",
            ["Wizards"] = "Sorciers"
        },
        coins = {
            ["gain"] = {PLURAL = "%s a gagné %d pièces", SINGULAR = "%s a gagné 1 pièce"},
            ["spend"] = {PLURAL = "%s a dépensé %d pièces", SINGULAR = "%s a dépensé 1 pièce"}
        },
        settings = {
            ["sfx"] = "Sons"
        },
        logs = {
            NEW_CARD = {
                ["Skill"] = "[%s]%s obtient la compétence [%s]%s[-][-]",
                ["Green"] = "[%s]%s obtient le soutien des [b]%s[/b][-]",
                ["Landmark"] = "%s possède [%s][b]%s[/b][-]",
                ["Allies"] = "[%s]%s fait appel à %s[b][%s]%s[-][/b] ![-]"
            },
        },
        effects = {
            ["Turn"] = "Prendre un autre tour après avoir fini celui-ci",
            ["Coin"] = "Prendre 1 pièce de la réserve",
            ["NewUnit"] = "Placer 1 unité dans n'importe quelle région",
            ["DestroyFortress"] = "Retirez 1 Forteresse ennemie d'une région de votre choix et rendez-la à votre adversaire",
            ["AnyRegion"] = "Placez toutes les Unités concernées dans 1 région de votre choix",
            ["NoCost"] = "Ignorez le surcoût en Pièces",
            ["Movements"] = "Bénéficiez de 2 déplacements sur le plateau central",
            ["AddUnit"] = "Placer 1 unité supplémentaire dans la région choisie",
            ["Quest"] = "Faites progresser votre personnage de 1 case sur la piste de la Quête de l'Anneau"
        },
        sources = {
            HELPSHEET = {"https://i.imgur.com/5cIC6Nj.jpeg", "https://i.imgur.com/cgWpVu8.jpeg"},
            ALLIES_SHEET = {
                ["Fellowship"] = {
                    "https://i.imgur.com/YCxqYz0.jpeg",
                    "https://i.imgur.com/VVJtDTg.jpeg",
                    "https://i.imgur.com/t9w3FkD.jpeg",
                    "https://i.imgur.com/VAovWfv.jpeg"
                },
                ["Sauron"] = {
                    "https://i.imgur.com/tQe0JAC.jpeg",
                    "https://i.imgur.com/xGNrySl.jpeg",
                    "https://i.imgur.com/acCSAAS.jpeg",
                    "https://i.imgur.com/v5b9lLH.jpeg"
                }
            },
            RULES = "https://cdn.svc.asmodee.net/production-rprod/storage/games/7-wonders-LOTR/rules/7dume-fr01-rules-1725540545ZKDg1.pdf",
            ALLIES_RULES = "https://cdn.svc.asmodee.net/production-rprod/storage/games/7-wonders-LOTR/allies/rules/7dume-fp-fr01-rules-1759150501ySyRp.pdf"
        }
    },
    -- Spanish translations (es)
    ["es"] = {
        CHAPTER_BEGINS = "¡Comienza el capítulo %s!",
        PLAYER_TURN = "Turno de %s",
        VICTORY = {
            ["conquering"] = "¡%s gana conquistando la Tierra Media!",
            ["quest"] = "¡%s gana completando la Misión del Anillo!",
            ["support"] = "¡%s gana consiguiendo el apoyo de 6 Razas diferentes!",
            ["finished"] = "¡%s gana por estar presente en más regiones!"
        },
        BATTLE_WIN = "¡%s gana la batalla por [b]%s[/b]!",
        BATTLE_DRAW = "¡Aniquilación mutua en [b]%s[/b]!",
        GAME_OVER = "¡Fin del juego!",
        TIE_GAME = "¡Es un empate!",
        SESSION_RESTORED = "¡Sesión anterior restaurada!",
        STATS_SENT = "¡Estadísticas del juego enviadas con éxito!",
        QUEST_ADVANCE = "%s avanza en la Misión del Anillo",
        QUEST_ALERT = "¡Avanza [b]%d[/b] casilla(s) en el marcador de la Misión del Anillo!",
        BUILD_FORTRESS = "%s ha construido una fortaleza en [b]%s[/b]",
        CONFLICT_WARNING = "¡Hay conflictos sin resolver en la Tierra Media!",
        CHOOSE_ALLY_EFFECT = "Elige el efecto de Aliado que quieres activar:",
        LANDMARK_BLOCKED = "¡Sauron bloquea el camino hacia [%s]%s[-]!",
        ALLIANCE_BLOCKED = "[%s]¡Sauron corta la ayuda de [b]%s[/b]![-]",
        SAURON_SCORE_LOCKED = "[%s]¡Tom Bombadil retrasa al Nazgûl en [b][%s]%s[-][/b] paso(s)![-]",
        CANT_GO_THROUGH_POUCHES = "✖ ¡No puedes revisar las bolsas de otros!",
        CANT_APPLY_POWER_ON_YOURSELF = "✖ ¡No puedes aplicar este poder sobre ti mismo!",
        CANT_USE_POWER = "✖ ¡No puedes usar este poder aquí!",
        DENIED = "¡Denegado!",
        LANGUAGE = "Idioma",
        LANG_CHANGED = "✔ Idioma cambiado a español",
        PROMO_TILES = "Fichas Promocionales",
        EXPANSIONS = "Expansiones",
        ALLIES = "Aliados",
        CONFIRM = "Confirmar",
        START_GAME = "Comenzar Capítulo I",
        END_TURN = "Terminar Turno",
        LEADERBOARD = "Tabla de Líderes",
        SEND_STATS = "Enviar Estadísticas",
        COMMENT = "Comentario opcional",
        NO_THANKS = "No, gracias",
        RULES = "Reglas",
        ALLIES_RULES = "Reglas de Aliados",
        ALLIES_SHEET = {
            ["Fellowship"] = "Aliados de la Comunidad",
            ["Sauron"] = "Aliados de Sauron"
        },
        HELPSHEET = "Hoja de Ayuda",
        RACE_EFFECTS = "Efectos de Razas",
        LOG = "REGISTRO",
        players = {
            ["Fellowship"] = "Comunidad",
            ["Sauron"] = "Sauron"
        },
        skills = {
            ["Ruse"] = "Astucia",
            ["Strength"] = "Fuerza",
            ["Courage"] = "Valor",
            ["Knowledge"] = "Sabiduría",
            ["Leadership"] = "Liderazgo"
        },
        landmarks = {
            ["Barad-Dûr"] = "Barad-Dûr",
            ["Helm's Deep"] = "Abismo de Helm",
            ["Isengard"] = "Isengard",
            ["Bree"] = "Bree",
            ["Erebor"] = "Erebor",
            ["Minas Tirith"] = "Minas Tirith",
            ["Grey Havens"] = "Puertos Grises",
            ["The Shire"] = "La Comarca",
            ["Grond"] = "Grond"
        },
        regions = {
            ["Lindon"] = "Lindon",
            ["Arnor"] = "Arnor",
            ["Rhovanion"] = "Rhovanion",
            ["Rohan"] = "Rohan",
            ["Gondor"] = "Gondor",
            ["Enedwaith"] = "Enedwaith",
            ["Mordor"] = "Mordor"
        },
        races = {
            ["Elves"] = "Elfos",
            ["Dwarves"] = "Enanos",
            ["Hobbits"] = "Hobbits",
            ["Humans"] = "Hombres",
            ["Ents"] = "Ents",
            ["Wizards"] = "Magos"
        },
        coins = {
            ["gain"] = {PLURAL = "%s ha ganado %d monedas", SINGULAR = "%s ha ganado 1 moneda"},
            ["spend"] = {PLURAL = "%s ha gastado %d monedas", SINGULAR = "%s ha gastado 1 moneda"}
        },
        settings = {
            ["sfx"] = "Sonidos"
        },
        logs = {
            NEW_CARD = {
                ["Skill"] = "[%s]%s obtiene la habilidad [%s]%s[-][-]",
                ["Green"] = "[%s]%s obtiene el apoyo de los [b]%s[/b][-]",
                ["Landmark"] = "%s posee [%s][b]%s[/b][-]",
                ["Allies"] = "[%s]%s llama a %s[b][%s]%s[-][/b]![-]"
            },
        },
        effects = {
            ["Turn"] = "Tomar otro turno después de terminar este",
            ["Coin"] = "Tomar 1 moneda de la reserva",
            ["NewUnit"] = "Colocar 1 unidad en cualquier región",
            ["DestroyFortress"] = "Retira 1 Fortaleza enemiga de cualquier región y devuélvesela a tu oponente",
            ["AnyRegion"] = "Coloca todas las Unidades indicadas en 1 región de tu elección",
            ["NoCost"] = "Ignora el coste adicional de Monedas",
            ["Movements"] = "Completa 2 movimientos en el tablero central",
            ["AddUnit"] = "Colocar 1 unidad adicional en la región elegida",
            ["Quest"] = "Mueve a tu personaje 1 casilla en el marcador de la Misión del Anillo"
        },
        sources = {
            HELPSHEET = {"https://i.imgur.com/kngSxcF.jpeg", "https://i.imgur.com/KpBBVR9.jpeg"},
            ALLIES_SHEET = {
                ["Fellowship"] = {
                    "https://i.imgur.com/fKQPH7j.jpeg",
                    "https://i.imgur.com/CL3Gpmx.jpeg",
                    "https://i.imgur.com/9QQJ4ms.jpeg",
                    "https://i.imgur.com/HgSeYwf.jpeg"
                },
                ["Sauron"] = {
                    "https://i.imgur.com/KxgtiGq.jpeg",
                    "https://i.imgur.com/GDHi6SZ.jpeg",
                    "https://i.imgur.com/2tqQKE5.jpeg",
                    "https://i.imgur.com/yBxmrMn.jpeg"
                }
            },
            RULES = "https://cdn.svc.asmodee.net/production-rprod/storage/games/7-wonders-LOTR/rules/7dume-es01-rules-172554054591kva.pdf",
            ALLIES_RULES = "https://cdn.svc.asmodee.net/production-rprod/storage/games/7-wonders-LOTR/allies/rules/7dume-fp-es01-rules-1759150495cgEXq.pdf"
        }
    },
    -- Polish translations (pl)
    ["pl"] = {
        CHAPTER_BEGINS = "Rozpoczyna się rozdział %s!",
        PLAYER_TURN = "Tura gracza %s",
        VICTORY = {
            ["conquering"] = "%s wygrywa poprzez podbój Śródziemia!",
            ["quest"] = "%s wygrywa poprzez ukończenie Wyprawy Pierścienia!",
            ["support"] = "%s wygrywa dzięki wsparciu 6 różnych ras!",
            ["finished"] = "%s wygrywa, będąc obecnym w większej liczbie regionów!"
        },
        BATTLE_WIN = "%s wygrywa bitwę o [b]%s[/b]!",
        BATTLE_DRAW = "Wzajemne wyniszczenie w [b]%s[/b]!",
        GAME_OVER = "Koniec gry!",
        TIE_GAME = "Remis!",
        SESSION_RESTORED = "Poprzednia sesja została przywrócona!",
        STATS_SENT = "Statystyki gry zostały pomyślnie wysłane!",
        QUEST_ADVANCE = "%s posuwa się w Wyprawie Pierścienia",
        QUEST_ALERT = "Przesuń się o [b]%d[/b] pole(a) na torze Wyprawy Pierścienia!",
        BUILD_FORTRESS = "%s zbudował fortecę w [b]%s[/b]",
        CONFLICT_WARNING = "Są nierozwiązane konflikty w Śródziemiu!",
        CHOOSE_ALLY_EFFECT = "Wybierz efekt sojusznika do aktywacji:",
        LANDMARK_BLOCKED = "Sauron blokuje drogę do [%s]%s[-]!",
        ALLIANCE_BLOCKED = "[%s]Sauron odcina pomoc [b]%s[/b]![-]",
        SAURON_SCORE_LOCKED = "[%s]Tom Bombadil opóźnia Nazgûla o [b][%s]%s[-][/b] pole(a)![-]",
        CANT_GO_THROUGH_POUCHES = "✖ Nie możesz przeszukiwać sakiewek innych!",
        CANT_APPLY_POWER_ON_YOURSELF = "✖ Nie możesz zastosować tej mocy na sobie!",
        CANT_USE_POWER = "✖ Nie możesz użyć tej mocy tutaj!",
        DENIED = "Odmowa!",
        LANGUAGE = "Język",
        LANG_CHANGED = "✔ Język zmieniony na polski",
        PROMO_TILES = "Kafelki Promocyjne",
        EXPANSIONS = "Dodatki",
        ALLIES = "Sojusznicy",
        CONFIRM = "Potwierdź",
        START_GAME = "Rozpocznij Rozdział I",
        END_TURN = "Zakończ Turę",
        LEADERBOARD = "Tabela Wyników",
        SEND_STATS = "Wyślij Statystyki",
        COMMENT = "Opcjonalny komentarz",
        NO_THANKS = "Nie, dzięki",
        RULES = "Instrukcja",
        ALLIES_RULES = "Instrukcja Sojuszników",
        ALLIES_SHEET = {
            ["Fellowship"] = "Sojusznicy Drużyny",
            ["Sauron"] = "Sojusznicy Saurona"
        },
        HELPSHEET = "Ściągawka",
        RACE_EFFECTS = "Efekty Ras",
        LOG = "DZIENNIK",
        players = {
            ["Fellowship"] = "Drużyna",
            ["Sauron"] = "Sauron"
        },
        skills = {
            ["Ruse"] = "Przebiegłość",
            ["Strength"] = "Siła",
            ["Courage"] = "Odwaga",
            ["Knowledge"] = "Wiedza",
            ["Leadership"] = "Przywództwo"
        },
        landmarks = {
            ["Barad-Dûr"] = "Barad-Dûr",
            ["Helm's Deep"] = "Helmowy Jar",
            ["Isengard"] = "Isengard",
            ["Bree"] = "Bree",
            ["Erebor"] = "Erebor",
            ["Minas Tirith"] = "Minas Tirith",
            ["Grey Havens"] = "Szare Przystanie",
            ["The Shire"] = "Shire",
            ["Grond"] = "Grond"
        },
        regions = {
            ["Lindon"] = "Lindon",
            ["Arnor"] = "Arnor",
            ["Rhovanion"] = "Rhovanion",
            ["Rohan"] = "Rohan",
            ["Gondor"] = "Gondor",
            ["Enedwaith"] = "Enedwaith",
            ["Mordor"] = "Mordor"
        },
        races = {
            ["Elves"] = "Elfowie",
            ["Dwarves"] = "Krasnoludowie",
            ["Hobbits"] = "Hobbici",
            ["Humans"] = "Ludzie",
            ["Ents"] = "Entowie",
            ["Wizards"] = "Czarodzieje"
        },
        coins = {
            ["gain"] = {PLURAL = "%s otrzymał %d monet", SINGULAR = "%s otrzymał 1 monetę"},
            ["spend"] = {PLURAL = "%s wydał %d monet", SINGULAR = "%s wydał 1 monetę"}
        },
        settings = {
            ["sfx"] = "Dźwięki"
        },
        logs = {
            NEW_CARD = {
                ["Skill"] = "[%s]%s otrzymuje umiejętność [%s]%s[-][-]",
                ["Green"] = "[%s]%s zyskuje wsparcie [b]%s[/b][-]",
                ["Landmark"] = "%s posiada [%s][b]%s[/b][-]",
                ["Allies"] = "[%s]%s wzywa %s[b][%s]%s[-][/b]![-]"
            },
        },
        effects = {
            ["Turn"] = "Wykonaj dodatkową turę po zakończeniu tej",
            ["Coin"] = "Weź 1 monetę z banku",
            ["NewUnit"] = "Umieść 1 jednostkę w dowolnym regionie",
            ["DestroyFortress"] = "Usuń 1 twierdzę przeciwnika z dowolnego regionu i zwróć ją przeciwnikowi",
            ["AnyRegion"] = "Umieść wszystkie wskazane jednostki w 1 wybranym regionie",
            ["NoCost"] = "Zignoruj dodatkowy koszt w monetach",
            ["Movements"] = "Wykonaj 2 ruchy na planszy głównej",
            ["AddUnit"] = "Umieść 1 dodatkową jednostkę w wybranym regionie",
            ["Quest"] = "Przesuń swoją postać o 1 pole na torze Wyprawy Pierścienia"
        },
        sources = {
            HELPSHEET = {"https://i.imgur.com/Tu9OYg0.jpeg", "https://i.imgur.com/HlM9QMO.jpeg"},
            ALLIES_SHEET = {
                ["Fellowship"] = {
                    "https://i.imgur.com/j8mAZk1.jpeg",
                    "https://i.imgur.com/l64TorH.jpeg",
                    "https://i.imgur.com/8ghKdkw.jpeg",
                    "https://i.imgur.com/G0eCiks.jpeg"
                },
                ["Sauron"] = {
                    "https://i.imgur.com/xc8iTfs.jpeg",
                    "https://i.imgur.com/ovqfjuc.jpeg",
                    "https://i.imgur.com/fShdvzu.jpeg",
                    "https://i.imgur.com/TPYlD8g.jpeg"
                }
            },
            RULES = "https://cdn.svc.asmodee.net/production-rprod/storage/games/7-wonders-LOTR/rules/7dume-pl01-rules-1725540726vuGB3.pdf",
            ALLIES_RULES = "https://cdn.svc.asmodee.net/production-rprod/storage/games/7-wonders-LOTR/allies/rules/7dume-fp-pl01-rules-1759150510uuxrp.pdf"
        }
    },
    -- Italian translations (it)
    ["it"] = {
        CHAPTER_BEGINS = "Il capitolo %s inizia!",
        PLAYER_TURN = "Turno di %s",
        VICTORY = {
            ["conquering"] = "%s vince conquistando la Terra di Mezzo!",
            ["quest"] = "%s vince completando l'Impresa dell'Anello!",
            ["support"] = "%s vince ottenendo il sostegno di 6 Razze diverse!",
            ["finished"] = "%s vince essendo presente in più regioni!"
        },
        BATTLE_WIN = "%s vince la battaglia per [b]%s[/b]!",
        BATTLE_DRAW = "Annientamento reciproco a [b]%s[/b]!",
        GAME_OVER = "Fine partita!",
        TIE_GAME = "È un pareggio!",
        SESSION_RESTORED = "Sessione precedente ripristinata!",
        STATS_SENT = "Statistiche di gioco inviate con successo!",
        QUEST_ADVANCE = "%s avanza nell'Impresa dell'Anello",
        QUEST_ALERT = "Avanza di [b]%d[/b] casella/e sul tracciato Impresa dell'Anello!",
        BUILD_FORTRESS = "%s ha costruito una fortezza a [b]%s[/b]",
        CONFLICT_WARNING = "Ci sono conflitti irrisolti nella Terra di Mezzo!",
        CHOOSE_ALLY_EFFECT = "Scegli l'effetto Alleato da attivare:",
        LANDMARK_BLOCKED = "Sauron blocca la strada verso [%s]%s[-]!",
        ALLIANCE_BLOCKED = "[%s]Sauron interrompe l'aiuto di [b]%s[/b]![-]",
        SAURON_SCORE_LOCKED = "[%s]Tom Bombadil ritarda il Nazgûl di [b][%s]%s[-][/b] passo/i![-]",
        CANT_GO_THROUGH_POUCHES = "✖ Non puoi rovistare nelle borse degli altri!",
        CANT_APPLY_POWER_ON_YOURSELF = "✖ Non puoi applicare questo potere su te stesso!",
        CANT_USE_POWER = "✖ Non puoi usare questo potere qui!",
        DENIED = "Negato!",
        LANGUAGE = "Lingua",
        LANG_CHANGED = "✔ Lingua cambiata in italiano",
        PROMO_TILES = "Tessere Promo",
        EXPANSIONS = "Espansioni",
        ALLIES = "Alleati",
        CONFIRM = "Conferma",
        START_GAME = "Inizia Capitolo I",
        END_TURN = "Termina Turno",
        LEADERBOARD = "Classifica",
        SEND_STATS = "Invia Statistiche",
        COMMENT = "Commento opzionale",
        NO_THANKS = "No, grazie",
        RULES = "Regole",
        ALLIES_RULES = "Regole degli Alleati",
        ALLIES_SHEET = {
            ["Fellowship"] = "Alleati della Compagnia",
            ["Sauron"] = "Alleati di Sauron"
        },
        HELPSHEET = "Aiuto",
        RACE_EFFECTS = "Effetti delle Razze",
        LOG = "REGISTRO",
        players = {
            ["Fellowship"] = "Compagnia",
            ["Sauron"] = "Sauron"
        },
        skills = {
            ["Ruse"] = "Espediente",
            ["Strength"] = "Forza",
            ["Courage"] = "Coraggio",
            ["Knowledge"] = "Sapienza",
            ["Leadership"] = "Guida"
        },
        landmarks = {
            ["Barad-Dûr"] = "Barad-Dûr",
            ["Helm's Deep"] = "Fosso di Helm",
            ["Isengard"] = "Isengard",
            ["Bree"] = "Bree",
            ["Erebor"] = "Erebor",
            ["Minas Tirith"] = "Minas Tirith",
            ["Grey Havens"] = "Porti Grigi",
            ["The Shire"] = "Contea",
            ["Grond"] = "Grond"
        },
        regions = {
            ["Lindon"] = "Lindon",
            ["Arnor"] = "Arnor",
            ["Rhovanion"] = "Rhovanion",
            ["Rohan"] = "Rohan",
            ["Gondor"] = "Gondor",
            ["Enedwaith"] = "Enedwaith",
            ["Mordor"] = "Mordor"
        },
        races = {
            ["Elves"] = "Elfi",
            ["Dwarves"] = "Nani",
            ["Hobbits"] = "Hobbit",
            ["Humans"] = "Umani",
            ["Ents"] = "Ent",
            ["Wizards"] = "Maghi"
        },
        coins = {
            ["gain"] = {PLURAL = "%s ha guadagnato %d monete", SINGULAR = "%s ha guadagnato 1 moneta"},
            ["spend"] = {PLURAL = "%s ha speso %d monete", SINGULAR = "%s ha speso 1 moneta"}
        },
        settings = {
            ["sfx"] = "Suoni"
        },
        logs = {
            NEW_CARD = {
                ["Skill"] = "[%s]%s ottiene l'abilità [%s]%s[-][-]",
                ["Green"] = "[%s]%s ottiene il supporto dei [b]%s[/b][-]",
                ["Landmark"] = "%s possiede [%s][b]%s[/b][-]",
                ["Allies"] = "[%s]%s chiama %s[b][%s]%s[-][/b]![-]"
            },
        },
        effects = {
            ["Turn"] = "Prendi un altro turno dopo aver finito questo",
            ["Coin"] = "Prendi 1 moneta dalla riserva",
            ["NewUnit"] = "Piazza 1 unità in qualsiasi regione",
            ["DestroyFortress"] = "Rimuovi 1 Fortezza nemica da una qualsiasi regione e restituiscila al tuo avversario",
            ["AnyRegion"] = "Colloca tutte le Unità interessate in 1 regione di tua scelta",
            ["NoCost"] = "Ignora il costo aggiuntivo in Monete",
            ["Movements"] = "Completa 2 movimenti sulla plancia centrale",
            ["AddUnit"] = "Piazza 1 unità aggiuntiva nella regione scelta",
            ["Quest"] = "Muovi il tuo personaggio di 1 casella sul tracciato Impresa dell'Anello"
        },
        sources = {
            HELPSHEET = {"https://i.imgur.com/uv0zQwm.jpeg", "https://i.imgur.com/G7W7Aub.jpeg"},
            ALLIES_SHEET = {
                ["Fellowship"] = {
                    "https://i.imgur.com/PtTMy6U.jpeg",
                    "https://i.imgur.com/e1vDDOQ.jpeg",
                    "https://i.imgur.com/BI4aihw.jpeg",
                    "https://i.imgur.com/C1FLish.jpeg"},
                ["Sauron"] = {
                    "https://i.imgur.com/kTkcAA8.jpeg",
                    "https://i.imgur.com/yt1aBar.jpeg",
                    "https://i.imgur.com/tWK2NPk.jpeg",
                    "https://i.imgur.com/z5hlpOw.jpeg"
                }
            },
            RULES = "https://cdn.svc.asmodee.net/production-rprod/storage/games/7-wonders-LOTR/rules/7dume-it01-rules-1725540546Lio8m.pdf",
            ALLIES_RULES = "https://cdn.svc.asmodee.net/production-rprod/storage/games/7-wonders-LOTR/allies/rules/7dume-fp-it01-rules-1759150494lHlw4.pdf"
        }
    },
    -- Dutch translations (nl)
    ["nl"] = {
        CHAPTER_BEGINS = "Hoofdstuk %s begint!",
        PLAYER_TURN = "%s is aan de beurt",
        VICTORY = {
            ["conquering"] = "%s wint door Midden-aarde te veroveren!",
            ["quest"] = "%s wint door de zoektocht naar de Ring te voltooien!",
            ["support"] = "%s wint met de hulp van 6 verschillende volkeren!",
            ["finished"] = "%s wint door in meer gebieden aanwezig te zijn!"
        },
        BATTLE_WIN = "%s wint de strijd om [b]%s[/b]!",
        BATTLE_DRAW = "Wederzijdse vernietiging in [b]%s[/b]!",
        GAME_OVER = "Spel afgelopen!",
        TIE_GAME = "Het is gelijkspel!",
        SESSION_RESTORED = "Vorige sessie hersteld!",
        STATS_SENT = "Spelstatistieken succesvol verzonden!",
        QUEST_ADVANCE = "%s vordert op de zoektocht naar de Ring",
        QUEST_ALERT = "Beweeg [b]%d[/b] vakje(s) op de zoektocht naar de Ring!",
        BUILD_FORTRESS = "%s heeft een fort gebouwd in [b]%s[/b]",
        CONFLICT_WARNING = "Er zijn onopgeloste conflicten in Midden-aarde!",
        CHOOSE_ALLY_EFFECT = "Kies welk bondgenoteneffect je activeert:",
        LANDMARK_BLOCKED = "Sauron blokkeert de weg naar [%s]%s[-]!",
        ALLIANCE_BLOCKED = "[%s]Sauron snijdt de hulp van [b]%s[/b] af![-]",
        SAURON_SCORE_LOCKED = "[%s]Tom Bombadil vertraagt de Nazgûl met [b][%s]%s[-][/b] stap(pen)![-]",
        CANT_GO_THROUGH_POUCHES = "✖ Je kunt niet door andermans buidels gaan!",
        CANT_APPLY_POWER_ON_YOURSELF = "✖ Je kunt deze kracht niet op jezelf toepassen!",
        CANT_USE_POWER = "✖ Je kunt deze kracht hier niet gebruiken!",
        DENIED = "Geweigerd!",
        LANGUAGE = "Taal",
        LANG_CHANGED = "✔ Taal gewijzigd naar Nederlands",
        PROMO_TILES = "Promo Tegels",
        EXPANSIONS = "Uitbreidingen",
        ALLIES = "Bondgenoten",
        CONFIRM = "Bevestigen",
        START_GAME = "Start Hoofdstuk I",
        END_TURN = "Beurt Beëindigen",
        LEADERBOARD = "Scorebord",
        SEND_STATS = "Statistieken Verzenden",
        COMMENT = "Optionele opmerking",
        NO_THANKS = "Nee, bedankt",
        RULES = "Regels",
        ALLIES_RULES = "Regels van Bondgenoten",
        ALLIES_SHEET = {
            ["Fellowship"] = "Bondgenoten van de Gemeenschap",
            ["Sauron"] = "Bondgenoten van Sauron"
        },
        HELPSHEET = "Hulpkaart",
        RACE_EFFECTS = "Raseffecten",
        LOG = "LOGBOEK",
        players = {
            ["Fellowship"] = "Gemeenschap",
            ["Sauron"] = "Sauron"
        },
        skills = {
            ["Ruse"] = "Sluwheid",
            ["Strength"] = "Kracht",
            ["Courage"] = "Moed",
            ["Knowledge"] = "Kennis",
            ["Leadership"] = "Leiderschap"
        },
        landmarks = {
            ["Barad-Dûr"] = "Barad-Dûr",
            ["Helm's Deep"] = "Helmsdiepte",
            ["Isengard"] = "Isengard",
            ["Bree"] = "Bree",
            ["Erebor"] = "Erebor",
            ["Minas Tirith"] = "Minas Tirith",
            ["Grey Havens"] = "Grijze Havens",
            ["The Shire"] = "Het Graafschap",
            ["Grond"] = "Grond"
        },
        regions = {
            ["Lindon"] = "Lindon",
            ["Arnor"] = "Arnor",
            ["Rhovanion"] = "Rhovanion",
            ["Rohan"] = "Rohan",
            ["Gondor"] = "Gondor",
            ["Enedwaith"] = "Enedwaith",
            ["Mordor"] = "Mordor"
        },
        races = {
            ["Elves"] = "Elfen",
            ["Dwarves"] = "Dwergen",
            ["Hobbits"] = "Hobbits",
            ["Humans"] = "Mensen",
            ["Ents"] = "Enten",
            ["Wizards"] = "Tovenaars"
        },
        coins = {
            ["gain"] = {PLURAL = "%s heeft %d munten gekregen", SINGULAR = "%s heeft 1 munt gekregen"},
            ["spend"] = {PLURAL = "%s heeft %d munten uitgegeven", SINGULAR = "%s heeft 1 munt uitgegeven"}
        },
        settings = {
            ["sfx"] = "Geluiden"
        },
        logs = {
            NEW_CARD = {
                ["Skill"] = "[%s]%s krijgt de vaardigheid [%s]%s[-][-]",
                ["Green"] = "[%s]%s krijgt de steun van de [b]%s[/b][-]",
                ["Landmark"] = "%s bezit [%s][b]%s[/b][-]",
                ["Allies"] = "[%s]%s roept %s[b][%s]%s[-][/b] op![-]"
            },
        },
        effects = {
            ["Turn"] = "Neem nog een beurt na het voltooien van deze",
            ["Coin"] = "Neem 1 munt uit de reserve",
            ["NewUnit"] = "Plaats 1 eenheid in elke regio",
            ["DestroyFortress"] = "Verwijder 1 vijandelijke vesting uit een willekeurig gebied en geef die terug aan je tegenstander",
            ["AnyRegion"] = "Plaats alle aangegeven eenheden in 1 gebied naar keuze",
            ["NoCost"] = "Negeer de extra kosten in Munten",
            ["Movements"] = "Voltooi 2 bewegingen op het centrale speelbord",
            ["AddUnit"] = "Plaats 1 extra eenheid in de gekozen regio",
            ["Quest"] = "Verplaats je personage 1 vakje op de zoektocht naar de Ring"
        },
        sources = {
            HELPSHEET = {"https://i.imgur.com/y3r78x0.jpeg", "https://i.imgur.com/USzxRIz.jpeg"},
            ALLIES_SHEET = {
                ["Fellowship"] = {
                    "https://i.imgur.com/yITvzsq.jpeg",
                    "https://i.imgur.com/RSqkDu3.jpeg",
                    "https://i.imgur.com/gnSX7oZ.jpeg",
                    "https://i.imgur.com/ONDeaot.jpeg"
                },
                ["Sauron"] = {
                    "https://i.imgur.com/ayCvwp5.jpeg",
                    "https://i.imgur.com/wHmrJuj.jpeg",
                    "https://i.imgur.com/bhbOT49.jpeg",
                    "https://i.imgur.com/bWq0a0Z.jpeg"
                }
            },
            RULES = "https://cdn.svc.asmodee.net/production-rprod/storage/games/7-wonders-LOTR/rules/7dume-nl01-rules-1725540547o9xQt.pdf",
            ALLIES_RULES = "https://cdn.svc.asmodee.net/production-rprod/storage/games/7-wonders-LOTR/allies/rules/7dume-fp-nl01-rules-1759150506NCTS6.pdf"
        }
    },
    -- Japanese translations (ja)
    ["ja"] = {
        CHAPTER_BEGINS = "第%s章が始まります！",
        PLAYER_TURN = "%sのターン",
        VICTORY = {
            ["conquering"] = "%sが中つ国を征服して勝利！",
            ["quest"] = "%sが指輪の旅を達成して勝利！",
            ["support"] = "%sが6種族の支持を得て勝利！",
            ["finished"] = "%sがより多くの地域に存在して勝利！"
        },
        BATTLE_WIN = "%sが[b]%s[/b]での戦いに勝利！",
        BATTLE_DRAW = "[b]%s[/b]で相互殲滅！",
        GAME_OVER = "ゲーム終了！",
        TIE_GAME = "引き分け！",
        SESSION_RESTORED = "前回のセッションが復元されました！",
        STATS_SENT = "ゲーム統計が正常に送信されました！",
        QUEST_ADVANCE = "%sが指輪の旅を進める",
        QUEST_ALERT = "指輪の旅トラックで[b]%d[/b]マス進んでください！",
        BUILD_FORTRESS = "%sが[b]%s[/b]に要塞を建設",
        CONFLICT_WARNING = "中つ国に未解決の紛争があります！",
        CHOOSE_ALLY_EFFECT = "発動する同盟者の効果を選んでください：",
        LANDMARK_BLOCKED = "サウロンが[%s]%sへの道を塞いでいます！",
        ALLIANCE_BLOCKED = "[%s]サウロンが[b]%s[/b]の助けを断ちます！[-]",
        SAURON_SCORE_LOCKED = "[%s]トム・ボンバディルがナズグルを[b][%s]%s[-][/b]マス遅らせる！[-]",
        CANT_GO_THROUGH_POUCHES = "✖ 他人の袋を漁ることはできません！",
        CANT_APPLY_POWER_ON_YOURSELF = "✖ この能力は自分に適用できません！",
        CANT_USE_POWER = "✖ この能力はここでは使用できません！",
        DENIED = "拒否されました！",
        LANGUAGE = "言語",
        LANG_CHANGED = "✔ 言語が日本語に変更されました",
        PROMO_TILES = "プロモタイル",
        EXPANSIONS = "拡張",
        ALLIES = "同盟者",
        CONFIRM = "確認",
        START_GAME = "第1章を開始",
        END_TURN = "ターン終了",
        LEADERBOARD = "リーダーボード",
        SEND_STATS = "統計を送信",
        COMMENT = "任意のコメント",
        NO_THANKS = "いいえ、結構です",
        RULES = "ルール",
        ALLIES_RULES = "同盟者のルール",
        ALLIES_SHEET = {
            ["Fellowship"] = "指輪の仲間の同盟者",
            ["Sauron"] = "サウロンの同盟者"
        },
        HELPSHEET = "ヘルプシート",
        RACE_EFFECTS = "種族効果",
        LOG = "ログ",
        players = {
            ["Fellowship"] = "指輪の仲間",
            ["Sauron"] = "サウロン"
        },
        skills = {
            ["Ruse"] = "策略",
            ["Strength"] = "武力",
            ["Courage"] = "勇気",
            ["Knowledge"] = "知識",
            ["Leadership"] = "統率力"
        },
        landmarks = {
            ["Barad-Dûr"] = "バラド＝ドゥア",
            ["Helm's Deep"] = "ヘルム峡谷",
            ["Isengard"] = "アイゼンガルド",
            ["Bree"] = "ブリー",
            ["Erebor"] = "エレボール",
            ["Minas Tirith"] = "ミナス・ティリス",
            ["Grey Havens"] = "灰色港",
            ["The Shire"] = "ホビット庄",
            ["Grond"] = "グロンド"
        },
        regions = {
            ["Lindon"] = "リンドン",
            ["Arnor"] = "アルノール",
            ["Rhovanion"] = "ロヴァニオン",
            ["Rohan"] = "ローハン",
            ["Gondor"] = "ゴンドール",
            ["Enedwaith"] = "エネドワイス",
            ["Mordor"] = "モルドール"
        },
        races = {
            ["Elves"] = "エルフ",
            ["Dwarves"] = "ドワーフ",
            ["Hobbits"] = "ホビット",
            ["Humans"] = "人間",
            ["Ents"] = "エント",
            ["Wizards"] = "魔法使い"
        },
        coins = {
            ["gain"] = {PLURAL = "%sが%d枚のコインを獲得", SINGULAR = "%sが1枚のコインを獲得"},
            ["spend"] = {PLURAL = "%sが%d枚のコインを消費", SINGULAR = "%sが1枚のコインを消費"}
        },
        settings = {
            ["sfx"] = "効果音"
        },
        logs = {
            NEW_CARD = {
                ["Skill"] = "[%s]%sが[%s]%s[-]スキルを獲得[-]",
                ["Green"] = "[%s]%sが[b]%s[/b]の支援を獲得[-]",
                ["Landmark"] = "%sが[%s][b]%s[/b][-]を取得",
                ["Allies"] = "[%s]%sが%s[b][%s]%s[-][/b]を呼びます！[-]"
            },
        },
        effects = {
            ["Turn"] = "このターンを終えた後、もう一度ターンを行う",
            ["Coin"] = "備蓄から1枚のコインを取る",
            ["NewUnit"] = "任意の地域に1体のユニットを配置",
            ["DestroyFortress"] = "任意の地域から敵の要塞を1つ取り除き、対戦相手に戻す",
            ["AnyRegion"] = "示されたユニットをすべて、選んだ1つの地域に配置する",
            ["NoCost"] = "追加のコインコストを無視する",
            ["Movements"] = "中央ボードで2回移動する",
            ["AddUnit"] = "選択した地域に1体の追加ユニットを配置",
            ["Quest"] = "自分のキャラクターを指輪の旅トラックで1マス進める"
        },
        sources = {
            HELPSHEET = {"https://i.imgur.com/03WMlyh.jpeg", "https://i.imgur.com/hYBBwFb.jpeg"},
            ALLIES_SHEET = {
                ["Fellowship"] = {
                    "https://i.imgur.com/RUAe2X7.jpeg",
                    "https://i.imgur.com/DmPbO2p.jpeg",
                    "https://i.imgur.com/avHACCa.jpeg",
                    "https://i.imgur.com/PEwPs5m.jpeg"
                },
                ["Sauron"] = {
                    "https://i.imgur.com/KBASHJj.jpeg",
                    "https://i.imgur.com/nyV8zCE.jpeg",
                    "https://i.imgur.com/AkIJAsy.jpeg",
                    "https://i.imgur.com/G7LBBzI.jpeg"
                }
            },
            RULES = "https://cdn.svc.asmodee.net/production-rprod/storage/games/7-wonders-LOTR/rules/7dume-ja01-rules-1725540839LWNqm.pdf",
            ALLIES_RULES = "https://cdn.svc.asmodee.net/production-rprod/storage/games/7-wonders-LOTR/allies/rules/7dume-fp-ja01-rules-175915049932k2w.pdf"
        }
    },
    -- Korean translations (ko)
    ["ko"] = {
        CHAPTER_BEGINS = "%s장이 시작됩니다!",
        PLAYER_TURN = "%s의 턴",
        VICTORY = {
            ["conquering"] = "%s가 가운데땅을 정복하여 승리!",
            ["quest"] = "%s가 반지 원정을 완수하여 승리!",
            ["support"] = "%s가 서로 다른 6종족의 지지를 얻어 승리!",
            ["finished"] = "%s가 더 많은 지역에 존재하여 승리!"
        },
        BATTLE_WIN = "%s가 [b]%s[/b]에서의 전투에서 승리!",
        BATTLE_DRAW = "[b]%s[/b]에서 상호 전멸!",
        GAME_OVER = "게임 종료!",
        TIE_GAME = "무승부입니다!",
        SESSION_RESTORED = "이전 세션이 복원되었습니다!",
        STATS_SENT = "게임 통계가 성공적으로 전송되었습니다!",
        QUEST_ADVANCE = "%s가 반지 원정을 전진시킵니다",
        QUEST_ALERT = "반지 원정 트랙에서 [b]%d[/b]칸 전진하세요!",
        BUILD_FORTRESS = "%s가 [b]%s[/b]에 요새를 건설",
        CONFLICT_WARNING = "중간계에 해결되지 않은 갈등이 있습니다!",
        CHOOSE_ALLY_EFFECT = "발동할 동맹 효과를 선택하세요:",
        LANDMARK_BLOCKED = "사우론이 [%s]%s로 가는 길을 막습니다!",
        ALLIANCE_BLOCKED = "[%s]사우론이 [b]%s[/b]의 도움을 끊습니다![-]",
        SAURON_SCORE_LOCKED = "[%s]톰 봄바딜이 나즈굴을 [b][%s]%s[-][/b]칸 늦춥니다![-]",
        CANT_GO_THROUGH_POUCHES = "✖ 다른 사람의 주머니를 뒤질 수 없습니다!",
        CANT_APPLY_POWER_ON_YOURSELF = "✖ 이 능력은 자신에게 적용할 수 없습니다!",
        CANT_USE_POWER = "✖ 이 능력은 여기에서 사용할 수 없습니다!",
        DENIED = "거부되었습니다!",
        LANGUAGE = "언어",
        LANG_CHANGED = "✔ 언어가 한국어로 변경되었습니다",
        PROMO_TILES = "프로모 타일",
        EXPANSIONS = "확장팩",
        ALLIES = "동맹",
        CONFIRM = "확인",
        START_GAME = "1장 시작",
        END_TURN = "턴 종료",
        LEADERBOARD = "순위표",
        SEND_STATS = "통계 전송",
        COMMENT = "선택적 댓글",
        NO_THANKS = "아니요, 괜찮습니다",
        RULES = "규칙",
        ALLIES_RULES = "동맹 규칙",
        ALLIES_SHEET = {
            ["Fellowship"] = "반지 원정대의 동맹",
            ["Sauron"] = "사우론의 동맹"
        },
        HELPSHEET = "도움말",
        RACE_EFFECTS = "종족 효과",
        LOG = "로그",
        players = {
            ["Fellowship"] = "반지 원정대",
            ["Sauron"] = "사우론"
        },
        skills = {
            ["Ruse"] = "계략",
            ["Strength"] = "힘",
            ["Courage"] = "용기",
            ["Knowledge"] = "지식",
            ["Leadership"] = "지도력"
        },
        landmarks = {
            ["Barad-Dûr"] = "바랏두르",
            ["Helm's Deep"] = "헬름 협곡",
            ["Isengard"] = "아이센가드",
            ["Bree"] = "브리",
            ["Erebor"] = "에레보르",
            ["Minas Tirith"] = "미나스 티리스",
            ["Grey Havens"] = "회색 항구",
            ["The Shire"] = "샤이어",
            ["Grond"] = "그론드"
        },
        regions = {
            ["Lindon"] = "린돈",
            ["Arnor"] = "아르노르",
            ["Rhovanion"] = "로바니온",
            ["Rohan"] = "로한",
            ["Gondor"] = "곤도르",
            ["Enedwaith"] = "에네드와이스",
            ["Mordor"] = "모르도르"
        },
        races = {
            ["Elves"] = "요정",
            ["Dwarves"] = "난쟁이",
            ["Hobbits"] = "호빗",
            ["Humans"] = "인간",
            ["Ents"] = "엔트",
            ["Wizards"] = "마법사"
        },
        coins = {
            ["gain"] = {PLURAL = "%s가 %d개의 동전을 획득", SINGULAR = "%s가 1개의 동전을 획득"},
            ["spend"] = {PLURAL = "%s가 %d개의 동전을 소모", SINGULAR = "%s가 1개의 동전을 소모"}
        },
        settings = {
            ["sfx"] = "효과음"
        },
        logs = {
            NEW_CARD = {
                ["Skill"] = "[%s]%s가 [%s]%s[-] 기술을 획득[-]",
                ["Green"] = "[%s]%s가 [b]%s[/b]의 지원을 획득[-]",
                ["Landmark"] = "%s가 [%s][b]%s[/b][-]를 획득",
                ["Allies"] = "[%s]%s가 %s[b][%s]%s[-][/b]를 부릅니다![-]"
            },
        },
        effects = {
            ["Turn"] = "이 턴을 마친 후 추가 턴을 가집니다",
            ["Coin"] = "예비에서 동전 1개를 가져갑니다",
            ["NewUnit"] = "임의의 지역에 유닛 1개를 배치합니다",
            ["DestroyFortress"] = "아무 지역에서나 적 요새 1개를 제거해 상대에게 돌려줍니다",
            ["AnyRegion"] = "표시된 모든 유닛을 원하는 1개 지역에 배치합니다",
            ["NoCost"] = "추가 동전 비용을 무시합니다",
            ["Movements"] = "중앙 보드에서 2번 이동합니다",
            ["AddUnit"] = "선택한 지역에 추가 유닛 1개를 배치합니다",
            ["Quest"] = "자신의 캐릭터를 반지 원정 트랙에서 1칸 이동합니다"
        },
        sources = {
            HELPSHEET = {"https://i.imgur.com/C7AtKoW.jpeg", "https://i.imgur.com/OhemUnK.jpeg"},
            ALLIES_SHEET = {
                ["Fellowship"] = {
                    "https://i.imgur.com/P7UWdaG.jpeg",
                    "https://i.imgur.com/8or7baX.jpeg",
                    "https://i.imgur.com/GadIltO.jpeg",
                    "https://i.imgur.com/Q3ELExC.jpeg"
                },
                ["Sauron"] = {
                    "https://i.imgur.com/rxO853h.jpeg",
                    "https://i.imgur.com/RRwaoKY.jpeg",
                    "https://i.imgur.com/z0ev8Oj.jpeg",
                    "https://i.imgur.com/gDCbgSt.jpeg"
                }
            },
            RULES = "https://cdn.svc.asmodee.net/production-rprod/storage/games/7-wonders-LOTR/rules/7dume-ko01-rules-1725540840SsMhz.pdf",
            ALLIES_RULES = "https://cdn.svc.asmodee.net/production-rprod/storage/games/7-wonders-LOTR/allies/rules/7dume-fp-ko01-rules-1759150502Vg8q7.pdf"
        }
    }
}

function localization.getCurrentLanguage()
    return currentLang
end

-- Helper function to get localized string with fallback
function localization.get(key, lang)
    lang = lang or LANG or localization.default

    -- Split nested keys (e.g., "VICTORY.conquering")
    local keys = {}
    for k in string.gmatch(key, "[^%.]+") do
        table.insert(keys, k)
    end

    -- Try to get from specified language
    local result = localization[lang]
    if result then
        for _, k in ipairs(keys) do
            if result[k] then
                result = result[k]
            else
                result = nil
                break
            end
        end
        if result then return result end
    end

    -- Fallback to default language
    result = localization[localization.default]
    if result then
        for _, k in ipairs(keys) do
            if result[k] then
                result = result[k]
            else
                return "[MISSING: " .. key .. "]"
            end
        end
    end

    return result or ("[MISSING: " .. key .. "]")
end

-- Helper function for formatted strings
function localization.format(key, lang, ...)
    local str = localization.get(key, lang)
    if str:find("MISSING:") then
        return str
    end
    return string.format(str, ...)
end

-- Helper function to check if a language is supported
function localization.isSupported(lang)
    return localization[lang] ~= nil
end

-- Helper function to get available languages
function localization.getAvailableLanguages()
    return availableLanguages
end

return localization

end)
__bundle_register("ui", function(require, _LOADED, __bundle_register, __bundle_modules)
--- UI management module for handling game interface updates and visibility
ui = {}

local visibleTo = {"Black", "Grey", "Yellow", "Red"}

--- Empty logging function (placeholder)
function ui.log()
end

function ui.updateRegionCounter(name, count)
    Global.UI.setAttribute(name .. "Regions", "text", count)
end

function ui.isShown(color)
    for _, v in ipairs(visibleTo) do
        if v == color then return true end
    end
    return false
end

function ui.hideForColor(color)
    for i, v in ipairs(visibleTo) do
        if v == color then
            table.remove(visibleTo, i)
            break
        end
    end

    local attr = table.concat(visibleTo, "|")
    return attr
end

function ui.showForColor(color)
    table.insert(visibleTo, color)

    local attr = table.concat(visibleTo, "|")
    return attr
end

function ui.updateQuestPanel(args)
    local playerSide = args.playerSide or nil
    local movesLeft = args.movesLeft or nil
    local lockLeft = args.lockLeft or nil

    if movesLeft then
        Global.UI.setAttribute("questCounter" .. playerSide, "text", movesLeft > 0 and movesLeft or "")

        if movesLeft <= 0 then
            Global.UI.setAttribute("moveQuestBtn" .. playerSide, "interactable", "false")
        elseif movesLeft > 0 then
            Global.UI.setAttribute("moveQuestBtn" .. playerSide, "interactable", "true")
        end
    end

    if not lockLeft then return end
    if lockLeft > 0 then
        Global.UI.setAttribute("questIconSauron", "image", "PowerFellow")
        Global.UI.setAttribute("lockCounter", "text", lockLeft)
        Global.UI.setAttribute("lockCounter", "active", "true")
    else
        Global.UI.setAttribute("questIconSauron", "image", "Ring")
        Global.UI.setAttribute("lockCounter", "active", "false")
    end
end

function ui.updateTracker(sauronScore, fellowScore)
    local fellowWidth = 200 - 200 / 14 * fellowScore
    local nazgulWidth = 200 / 14 * fellowScore + 200 / 14 * sauronScore
    Global.UI.setAttribute("fellowshipQuest", "width", fellowWidth)
    Global.UI.setAttribute("sauronQuest", "width", nazgulWidth)

    local fellowPercent = fellowScore / 14 * 50
    local nazgulPercent = sauronScore / 14 * 50 + fellowPercent
    Global.UI.setAttribute("progressFellow", "percentage", fellowPercent + 50)
    Global.UI.setAttribute("progressSauron", "percentage", nazgulPercent)
end

function ui.showTurnUI(playerColor)
    Global.UI.setAttribute("endTurnButton", "visibility", playerColor)
    Global.UI.setAttribute("endTurnButton", "active", "true")
    Global.UI.setAttribute("questPanel" .. (playerColor == "Red" and "Sauron" or "Fellowship"), "active", "true")
end

function ui.hideTurnUI(playerColor)
    Global.UI.setAttribute("endTurnButton", "active", "false")
    Global.UI.setAttribute("questPanel" .. (playerColor == "Red" and "Sauron" or "Fellowship"), "active", "false")
end

-- function ui.showTurnUI(player_color)
--     Global.UI.setAttribute("endTurnButton", "visibility", player_color)
--     Global.UI.setAttribute("endTurnButton", "active", "true")
--     Global.UI.setAttribute("questPanel", "visibility", player_color)
--     Global.UI.setAttribute("questPanel", "active", "true")
-- end

-- function ui.hideTurnUI()
--     Global.UI.setAttribute("endTurnButton", "active", "false")
--     Global.UI.setAttribute("questPanel", "active", "false")
-- end

function ui.updateSkill(playerSide, skill, amount)
    Global.UI.setAttribute(playerSide .. skill, "text", amount)
end

function ui.updateAlliance(playerSide, race, ally)
    Global.UI.setAttribute(playerSide .. race, "image", race .. "_" .. tostring(ally))
end

return ui
end)
__bundle_register("sounds", function(require, _LOADED, __bundle_register, __bundle_modules)
local sounds = {"End Turn", "New Chapter", "VictoryFellowship", "VictorySauron", "Landmark", "Coin", "Tie", "Battle", "NewAlly"}

local soundManager = "b5e104"

--- Plays a sound effect by name if sound effects are enabled
-- @param sound string The name of the sound to play
function sounds.play(sound)
    if not Global.getTable("game").sfx then
        return
    end
    local index = table.indexOf(sounds, sound)
    if not index then
        print("Sound not found: " .. sound)
        return
    end
    getObjectFromGUID(soundManager).AssetBundle.playTriggerEffect(index - 1)
end

--- Finds the index of a value in a table
-- @param t table The table to search
-- @param value any The value to find
-- @return number|nil The index of the value, or nil if not found
function table.indexOf(t, value)
    for i, v in ipairs(t) do
        if v == value then
            return i
        end
    end
    return nil
end

return sounds
end)
__bundle_register("allies", function(require, _LOADED, __bundle_register, __bundle_modules)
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
end)
__bundle_register("stats", function(require, _LOADED, __bundle_register, __bundle_modules)
local stats = {}

local colors = require("colors")

local WEB_REQUEST_URL = "https://script.google.com/macros/s/AKfycbxLpMMmruJN160GlnmMWZoQrD1ctA-iwW1xko1v9edwP1m5O0nbeQ9tvGer7T4nRpOh0w/exec"
local ROMAN = {"I", "II", "III"}
local SIDE_ORDER = {"Fellowship", "Sauron"}

function stats.makeSnapshot()
    local playerData = {}
    local players = require("players")

    local durationSeconds = os.time() - game.startTime
    --local minutes = math.floor(durationSeconds / 60)
    --local seconds = durationSeconds % 60
    --local duration = string.format("%02d:%02d", minutes, seconds)

    for _, side in ipairs(SIDE_ORDER) do
        local color = players.getSideColor(side)
        local player = players[color]
        local seatedPlayer = Player[color]

        table.insert(playerData, {
            side = side,
            name = seatedPlayer and seatedPlayer.steam_name or player.name,
            score = math.floor(player.score / 14 * 100),
            coins = players.getCoinCount(player),
            regions = players.getRegionsCount(player),
            races = players.getRacesCount(player),
            landmarks = players.getLandmarks(player)
        })
    end

    Global.setTable('snapshot', {
        duration = durationSeconds,
        winner = game.winner,
        condition = game.condition,
        chapter = ROMAN[math.min(game.chapterCount, 3)],
        allies = game.allies,
        shire = game.shire,
        grond = game.grond,
        playerData = playerData,
        comment = nil
    })
end

function stats.send(comment)
    local snapshot = Global.getTable('snapshot')
    if not snapshot then
        printToAll("No stats snapshot is available to send.", colors["Red"])
        return false
    end

    snapshot.comment = comment

    local headers = {
        ["Content-Type"] = "application/json",
        Accept = "text/plain",
    }

    local body = JSON.encode(snapshot)

    WebRequest.custom(WEB_REQUEST_URL, 'POST', true, body, headers, function(request)
        if request.is_error then
            printToAll("Request failed: " .. request.error, colors["Red"])
            print("wrong(!")
            return
        end

        local contentType = request.getResponseHeader("Content-Type") or ""
        if contentType ~= "text/plain" and not contentType:match("^text/plain;") then
            printToAll("Unexpected content type: " .. contentType, colors["Red"])
            print("wrong(!")
            return
        end

        if request.text and request.text:match("^Error:") then
            printToAll("Stats service returned an error: " .. request.text, colors["Red"])
            print("wrong(!")
            return
        end

        broadcastToAll("Game stats successfully sent!", colors["Light Green"])
    end)

    return true
end

return stats

end)
__bundle_register("logger", function(require, _LOADED, __bundle_register, __bundle_modules)
local logger = {}

local logTemp = {}
local loc = require("localization")

function logger.print(formatStr, values, color)
    values = values or {}
    color = color or "White"
    local logTag = loc.get("LOG", LANG)
    -- "[9B9B9B][%s][-] " .. 
    printToAll(string.format(formatStr, table.unpack(values)), color)
end

function logger.broadcast(formatStr, values, color)
    values = values or {}
    color = color or "White"
    broadcastToAll(string.format(formatStr, table.unpack(values)), color)
end

function logger.temp(guid)
    if logTemp[guid] ~= nil then return false end
    logTemp[guid] = true
    return true
end

function logger.refresh()
    logTemp = {}
end

return logger
end)
__bundle_register("middleearth", function(require, _LOADED, __bundle_register, __bundle_modules)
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
end)
__bundle_register("landmarks", function(require, _LOADED, __bundle_register, __bundle_modules)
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
end)
__bundle_register("chapters", function(require, _LOADED, __bundle_register, __bundle_modules)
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
end)
return __bundle_require("__root")