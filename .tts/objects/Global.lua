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

local allies = require("allies")

local GAME_MENU = "3d0ee5"

RULES_GUID = "5c287f"
ALLIES_RULES_GUID = "11d900"
NAZGUL_GUID = "cec60a"
FRODO_GUID = "e96f15"

local CHAPTER_ZONE = "6f7947"
local ROMAN = {"I", "II", "III"}

local availableColors = {"Yellow", "Red"}
local cardCache = {}
local usedCards = {}

LOGGING = true
LANG = loc.default

game = {currentPlayer = 1,
    chapterCount = 0,
    shire = true,
    grond = true,
    allies = false,
    winner = "",
    condition = "",
    startTime = nil,
    sfx = true,
    solo = false,
    botSide = "Red",
    botCharacter = "Witch-King",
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
        soloDeck = soloDeck,
        soloDiscard = soloDiscard,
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
        game.botCharacter = data.botCharacter or "Witch-King"
        if data.soloDeck then soloDeck = data.soloDeck end
        if data.soloDiscard then soloDiscard = data.soloDiscard end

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
        Wait.time(startBotTurn, 1.5)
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

--- Handles end turn button click, processes turn end logic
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
                broadcastToColor(string.format("[%s][b][%s] [/b][-][%s]%s[-]", colors.cards["Green"], loc.get("races." .. effect.race, LANG), colors.cards[cardType], loc.get("effects." .. name, LANG)), color, "White")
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
	if text == "!log" then
		LOGGING = not LOGGING
		Wait.time(function ()
            printToAll("Logging is " .. (LOGGING == true and "[FFFFFF]ON[-]" or "[FFFFFF]OFF[-]"), colors["Silver"])
		end, 0.1)
	elseif text == "!solo" then
        setSoloMode({enabled = not game.solo, botSide = game.botSide, character = game.botCharacter})
    elseif text == "!solo sauron" then
        setSoloMode({enabled = true, botSide = "Red", character = game.botCharacter})
    elseif text == "!solo fellowship" then
        setSoloMode({enabled = true, botSide = "Yellow", character = game.botCharacter})
    elseif text == "!solo off" then
        setSoloMode({enabled = false, botSide = game.botSide, character = game.botCharacter})
    elseif text == "!solo status" then
        local status = game.solo and "ON" or "OFF"
        local side = game.botSide == "Red" and "Sauron" or "Fellowship"
        broadcastToAll("[Solo] " .. status .. " | Bot: " .. side .. " | Character: " .. game.botCharacter, colors["Purple"])
    elseif text == "!solo help" then
        broadcastToAll("[Solo Commands] !solo | !solo sauron | !solo fellowship | !solo off | !solo status | !solo <character>", colors["Silver"])
        broadcastToAll("[Characters] witch-king | galadriel | tom-bombadil | saruman | elrond | smaug | sauron | gandalf | eowyns-stew", colors["Silver"])
    else
        local charCmd = text:match("^!solo (.+)$")
        if charCmd then
            local charMap = {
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
            local charName = charMap[charCmd:lower()]
            if charName then
                setSoloMode({enabled = game.solo, botSide = game.botSide, character = charName})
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

-- ============================================================
-- SOLO BOT (inline module — based on Solo Variant 1.3 by Tommaso_Martinoli)
-- Setup via chat: !solo, !solo sauron, !solo fellowship, !solo <character>, !solo status, !solo help
-- ============================================================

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

-- 12 Decision cards from the PDF (page 11).
-- "Preferred" in priority = character's preferred color(s).
-- dir "LR" = evaluate chapter cards left-to-right; "RL" = right-to-left.
local SOLO_DECISION_CARDS = {
    { dir = "LR", priority = {"Preferred", "BlueRed", "Green"},    repeat_ = "ring" },
    { dir = "RL", priority = {"Red",        "BlueRed", "Preferred"}, repeat_ = "ring" },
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

local CHAPTER_ZONE_GUID    = "6f7947"
local LANDMARK_SLOT_GUIDS  = {"cccc28", "16ed95", "25ca85"}
local LANDMARK_BASE_COST   = {7, 5, 2}
local REGION_GUIDS         = {"e80bf4", "449256", "80d93f", "9e8841", "c78a97", "99fa90", "33798b"}
local REGION_NAMES         = {
    ["e80bf4"] = "Arnor",      ["449256"] = "Gondor",   ["80d93f"] = "Rohan",
    ["9e8841"] = "Lindon",     ["c78a97"] = "Rhovanion", ["99fa90"] = "Enedwaith",
    ["33798b"] = "Mordor",
}

soloDeck    = {}
soloDiscard = {}

local function soloMsg(msg)
    broadcastToAll("[BOT] " .. msg, colors["Purple"])
end

local function soloShuffle(t)
    for i = #t, 2, -1 do
        local j = math.random(i)
        t[i], t[j] = t[j], t[i]
    end
end

local function soloInitDeck()
    soloDeck = {}
    soloDiscard = {}
    for i = 1, #SOLO_DECISION_CARDS do soloDeck[i] = i end
    soloShuffle(soloDeck)
end

local function soloDrawCard()
    if #soloDeck == 0 then
        soloDeck = soloDiscard
        soloDiscard = {}
        soloShuffle(soloDeck)
        soloMsg("Decision deck empty — reshuffled discard.")
    end
    local idx = table.remove(soloDeck, 1)
    table.insert(soloDiscard, idx)
    return SOLO_DECISION_CARDS[idx], idx
end

local function getChapterCards()
    local zone = getObjectFromGUID(CHAPTER_ZONE_GUID)
    if not zone then return {} end
    local cards = {}
    for _, obj in ipairs(zone.getObjects()) do
        if obj.type == "Card" then
            local pos = obj.getPosition()
            table.insert(cards, {obj = obj, x = pos.x, name = obj.getName()})
        end
    end
    table.sort(cards, function(a, b) return a.x < b.x end)
    return cards
end

local function cardMatchesPriority(obj, priorityColor, charPreferred)
    if priorityColor == "Preferred" then
        for _, pc in ipairs(charPreferred) do
            if obj.hasTag(pc) then return true end
        end
        return false
    elseif priorityColor == "BlueRed" then
        return obj.hasTag("Blue") or obj.hasTag("Red")
    else
        return obj.hasTag(priorityColor)
    end
end

local function findBotCard(decision, charData)
    local cards = getChapterCards()
    if #cards == 0 then return nil end

    local ordered = {}
    if decision.dir == "LR" then
        for i = 1, #cards do ordered[i] = cards[i] end
    else
        for i = #cards, 1, -1 do table.insert(ordered, cards[i]) end
    end

    local side = decision.dir == "LR" and "LEFT" or "RIGHT"

    for _, priorityColor in ipairs(decision.priority) do
        for pos, entry in ipairs(ordered) do
            if cardMatchesPriority(entry.obj, priorityColor, charData.preferred) then
                local ordinal = pos == 1 and "1st" or pos == 2 and "2nd" or pos == 3 and "3rd" or (pos .. "th")
                local label = priorityColor == "Preferred"
                    and table.concat(charData.preferred, "/") .. " (preferred)"
                    or priorityColor
                local displayName = entry.name ~= "" and (" (" .. entry.name .. ")") or ""
                return {
                    desc = label .. " card — " .. ordinal .. " from " .. side .. displayName,
                    colorHint = priorityColor,
                }
            end
        end
    end

    -- Fallback: first card in direction regardless of color
    local first = ordered[1]
    local displayName = first and first.name ~= "" and (" (" .. first.name .. ")") or ""
    return {
        desc = "any card — 1st from " .. side .. displayName .. " (no color match found)",
        colorHint = nil,
    }
end

local function getBotRegions(botSide)
    local result = {}
    for _, guid in ipairs(REGION_GUIDS) do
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
            table.insert(result, {name = REGION_NAMES[guid], botU = botU, playerU = playerU, botFort = botFort, playerFort = playerFort})
        end
    end
    return result
end

local function advisePlacement(botSide, numUnits)
    local regions = getBotRegions(botSide)
    local botRegionCount = 0
    for _, r in ipairs(regions) do
        if r.botU > 0 or r.botFort then botRegionCount = botRegionCount + 1 end
    end

    -- Priority 1: 7th region → Conquer Victory
    if botRegionCount == 6 then
        for _, r in ipairs(regions) do
            if r.botU == 0 and not r.botFort then
                soloMsg("  ↳ Place " .. numUnits .. " unit(s) in " .. r.name .. " for CONQUER VICTORY!")
                return
            end
        end
    end
    -- Priority 2: region with no bot presence
    for _, r in ipairs(regions) do
        if r.botU == 0 and not r.botFort then
            soloMsg("  ↳ Place " .. numUnits .. " unit(s) in " .. r.name .. " (no bot presence)")
            return
        end
    end
    -- Priority 3: contest player (no fortress)
    for _, r in ipairs(regions) do
        if r.playerU > 0 and r.playerU <= numUnits and not r.playerFort then
            soloMsg("  ↳ Place " .. numUnits .. " unit(s) in " .. r.name .. " (contest — player has no fortress)")
            return
        end
    end
    -- Priority 4: contest player (with fortress)
    for _, r in ipairs(regions) do
        if r.playerU > 0 and r.playerU <= numUnits then
            soloMsg("  ↳ Place " .. numUnits .. " unit(s) in " .. r.name .. " (contest — player has fortress)")
            return
        end
    end
    -- Priority 5: roll die
    local roll = math.random(#regions)
    soloMsg("  ↳ No clear target. Roll die → place " .. numUnits .. " unit(s) in " .. regions[roll].name)
end

local function announcePower(charData, botSide)
    local p = charData.power
    if p == "unit" then
        soloMsg("Character power: place 1 unit (same priorities as Red card):")
        advisePlacement(botSide, 1)
    elseif p == "move2" then
        soloMsg("Character power: 2 movements (Purple card movement priorities).")
    elseif p == "coins3" then
        soloMsg("Character power: gain 3 coins from supply.")
    elseif p == "coins" then
        soloMsg("Character power: gain coins per card value.")
    elseif p == "unitcoins" then
        soloMsg("Character power: place 1 unit + gain 3 coins.")
        advisePlacement(botSide, 1)
    end
end

local function announceCardEffect(card, botSide)
    local hint = card.colorHint
    if hint == "Red" then
        soloMsg("RED card → bot places all available units:")
        advisePlacement(botSide, 2)
    elseif hint == "Blue" or hint == "BlueRed" then
        soloMsg("BLUE card → advance bot Quest track (move Nazgûl or Frodo+Sam forward per card value). Resolve bonuses.")
    elseif hint == "Green" then
        soloMsg("GREEN card → bot takes a Race token.")
        soloMsg("  ↳ 2 matching Race symbols: reveal top 2 from pile, roll die to choose.")
        soloMsg("  ↳ 3 different Race symbols: reveal top from each of 3 piles, roll die to choose.")
    elseif hint == "Yellow" or hint == "Preferred" then
        soloMsg("YELLOW card → bot collects coins. Bot NEVER discards a card for coins.")
    elseif hint == "Grey" or hint == "Skill" then
        soloMsg("GREY/Skill card → bot ignores Skills. Discard this card without effect.")
    elseif hint == "Purple" then
        soloMsg("PURPLE card → bot removes player coins/units (first), then moves units (Purple priorities).")
    else
        soloMsg("Play the " .. card.desc .. " in the appropriate zone and resolve its effect.")
    end
end

local function getAvailableLandmarks()
    local available = {}
    for _, guid in ipairs(LANDMARK_SLOT_GUIDS) do
        local zone = getObjectFromGUID(guid)
        if zone then
            for _, obj in ipairs(zone.getObjects()) do
                if obj.type == "Tile" or obj.type == "Card" then
                    table.insert(available, obj.getName())
                end
            end
        end
    end
    return available
end

function setSoloMode(args)
    game.solo      = args.enabled
    game.botSide   = args.botSide or "Red"
    game.botCharacter = args.character or "Witch-King"
    if game.solo then
        soloInitDeck()
        local sideName = game.botSide == "Red" and "Sauron" or "Fellowship"
        broadcastToAll("Solo mode ON — bot plays " .. sideName .. " as " .. game.botCharacter .. ". Type !solo help for commands.", colors["Light Green"])
    else
        broadcastToAll("Solo mode OFF.", colors["Silver"])
    end
end

function startBotTurn()
    if not game.solo or game.chapterCount < 1 then return end

    local botSide   = game.botSide
    local charData  = SOLO_CHARACTERS[game.botCharacter]
    if not charData then
        soloMsg("Unknown character '" .. tostring(game.botCharacter) .. "'. Type !solo <character> to set one.")
        return
    end

    local sideName = botSide == "Red" and "Sauron" or "Fellowship"
    soloMsg("====== BOT TURN (" .. game.botCharacter .. " / " .. sideName .. ") ======")

    -- Step 1: Check landmark purchase
    local botPlayer     = players[botSide]
    local botCoins      = players.getCoinCount(botPlayer)
    local botRegions    = players.getRegionsCount(botPlayer)
    local baseCost      = LANDMARK_BASE_COST[game.chapterCount] or 2
    local landmarkCost  = baseCost + botRegions
    local availableLMs  = getAvailableLandmarks()

    soloMsg("Coins: " .. botCoins .. " | Landmark cost: " .. landmarkCost .. " (" .. baseCost .. " base + " .. botRegions .. " fortresses) | Available tiles: " .. #availableLMs)

    if botCoins >= landmarkCost and #availableLMs > 0 then
        if botRegions == 6 then
            soloMsg("LANDMARK: Bot buys the tile that places a fortress in its 7th region (Conquer Victory). Cost: " .. landmarkCost .. " coins. Execute this now.")
        else
            local roll = math.random(6)
            local pick = math.min(roll, #availableLMs)
            soloMsg("LANDMARK: Bot buys a tile. Roll d6 = " .. roll .. " → pick tile #" .. pick .. ": " .. (availableLMs[pick] or "?") .. ". Cost: " .. landmarkCost .. " coins. Execute this now.")
        end
        soloMsg("====== BOT TURN END — your turn ======")
        return
    end

    -- Step 2: Draw Decision card
    local decision, cardIdx = soloDrawCard()
    local priorityStr = table.concat(decision.priority, " → ")
    soloMsg("Decision card #" .. cardIdx .. ": [" .. decision.dir .. "] Priorities: " .. priorityStr)

    -- Step 3: Find and announce chapter card
    local card = findBotCard(decision, charData)
    if not card then
        soloMsg("No chapter cards in the zone. Bot passes.")
        soloMsg("====== BOT TURN END — your turn ======")
        return
    end
    soloMsg("PLAY: " .. card.desc)
    announceCardEffect(card, botSide)

    -- Step 4: Character power
    announcePower(charData, botSide)

    -- Step 5: Repeat turn check
    if charData.repeatSym and decision.repeat_ == charData.repeatSym then
        soloMsg("REPEAT TURN — Decision symbol matches character. Bot takes another turn!")
        soloMsg("====== (execute above first, then bot goes again) ======")
        Wait.time(startBotTurn, 2)
        return
    end

    soloMsg("====== BOT TURN END — your turn ======")
end

