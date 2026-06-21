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
local colors = require("colors")
local loc = require("localization")
local ui = require("ui")

local DEFAULT_CHARACTER = "Elrond"

local GAME_MENU_XML = [[
<Defaults>
    <Text class="title" font="Fonts/Ringbearer" fontSize="500" color="White" outline="Black" outlineSize="12"/>
    <Text class="btnText" font="Fonts/Ringbearer" fontStyle="Bold" fontSize="400" color="#FAC51C" outline="Black" outlineSize="10"/>
    <Text class="anironLabel" shadow="rgba(0 0 0 0.6)" shadowDistance="20 -20" offsetXY="0 -1500" fontSize="240" color="White" font="Aniron"/>
    <Text class="langName" color="White" shadow="rgba(0 0 0 0.6)" shadowDistance="20 -20" fontSize="240" font="Aniron"/>
    <Button class="switchTileBtn" width="2400" height="2400"/>
    <Button class="mainBtn" width="5000" height="1953" sprite="MainButton"/>
    <Button class="langBtn" padding="300 300 0 0" iconWidth="400" width="3200" height="680" color="" onClick="selectLanguage()" onMouseEnter="langHover()" onMouseExit="langUnhover()"/>
    <Button class="currentLangBtn" width="3200" height="680" padding="300 300 0 0" iconWidth="400" color="White" sprite="FrameSelected"/>
    <Image class="logo" scale="3 3" width="1500" height="1000"/>
    <HorizontalLayout class="contentList" height="500" showAnimation="FadeIn" hideAnimation="FadeOut"/>
</Defaults>

<Panel color="rgba(0 0 0 0.2)" scale="0.02 0.02" position="0 0 -12" rotation="0 0 180">
    <Panel id="setup" active="true" showAnimation="FadeIn" hideAnimation="FadeOut">
        <Panel active="true">
            <Button offsetXY="-200 -140" width="1600" height="750" sprite="RectButton" rectAlignment="UpperRight" onClick="switchOption(sfx)">
                <Text id="sfxText" class="btnText" fontSize="200">SFX: ON</Text>
            </Button>
        </Panel>
        <Panel>
            <Button offsetXY="-1800 -140" width="1000" height="750" sprite="RectButton" rectAlignment="UpperRight" onClick="showLanguageList">
                <Image id="langIcon" width="400" sprite="en_icon" preserveAspect="true"/>
            </Button>
        </Panel>
        <Panel>
            <Button id="backBtn" active="false" offsetXY="200 -140" onClick="prevPage" showAnimation="FadeIn" hideAnimation="FadeOut" animationDuration="0.15" width="1200" height="750" sprite="RectButton" rectAlignment="UpperLeft">
                <Text class="btnText" fontSize="500">←</Text>
            </Button>
        </Panel>
        <Panel offsetXY="0 -1000" height="800" color="rgba(0 0 0 0.66)" rectAlignment="UpperCenter">
            <Text id="setupTitle" class="title">Promo Tiles:</Text>
        </Panel>
        <VerticalLayout padding="2000 2000 1800 1000" childAlignment="UpperCenter">
        <Panel>
            <HorizontalLayout id="promoTiles" class="contentList">
                <Panel>
                    <Button id="shireBtn" class="switchTileBtn" sprite="shire" onClick="switchExpansion(shire)"/>
                    <Text id="shireLabel" class="anironLabel" text="The Shire"/>
                </Panel>
                <Panel>
                    <Button id="grondBtn" class="switchTileBtn" sprite="grond" onClick="switchExpansion(grond)"/>
                    <Text id="grondLabel" class="anironLabel" text="Grond"/>
                </Panel>
            </HorizontalLayout>
            <HorizontalLayout id="expansions" active="false" class="contentList">
                <Panel>
                    <Button id="alliesBtn" class="switchTileBtn" sprite="allies_disabled" onClick="switchExpansion(allies)"/>
                    <Text id="alliesLabel" class="anironLabel" text="Allies"/>
                </Panel>
            </HorizontalLayout>
            <HorizontalLayout id="gameMode" active="false" class="contentList" childAlignment="MiddleCenter" spacing="600">
                <Panel>
                    <Button id="mode2PlayerBtn" width="3000" height="1400" sprite="RectButton" onClick="selectMode(2player)">
                        <Text id="mode2PlayerText" class="btnText" fontSize="260">2 Player</Text>
                    </Button>
                </Panel>
                <Panel>
                    <Button id="modeSoloBtn" width="3000" height="1400" sprite="RectButton" onClick="selectMode(solo)">
                        <Text id="modeSoloText" class="btnText" fontSize="260">Solo</Text>
                    </Button>
                </Panel>
            </HorizontalLayout>
            <HorizontalLayout id="sideSelector" active="false" class="contentList" childAlignment="MiddleCenter" spacing="600">
                <Panel>
                    <Button id="sideFellowshipBtn" width="3000" height="1400" sprite="RectButton" onClick="selectSide(fellowship)">
                        <Text class="btnText" fontSize="220">Fellowship</Text>
                    </Button>
                </Panel>
                <Panel>
                    <Button id="sideSauronBtn" width="3000" height="1400" sprite="RectButton" onClick="selectSide(sauron)">
                        <Text class="btnText" fontSize="220">Sauron</Text>
                    </Button>
                </Panel>
            </HorizontalLayout>
            <VerticalLayout id="characterSelector" active="false" class="contentList" spacing="120" childAlignment="UpperCenter">
                <HorizontalLayout childAlignment="MiddleCenter" spacing="300">
                    <Button id="charWitchKingBtn"  width="2700" height="700" sprite="RectButton" onClick="selectCharacter(witch-king)"><Text class="btnText" fontSize="170">Witch-King</Text></Button>
                    <Button id="charGaladrielBtn"  width="2700" height="700" sprite="RectButton" onClick="selectCharacter(galadriel)"><Text class="btnText" fontSize="170">Galadriel</Text></Button>
                </HorizontalLayout>
                <HorizontalLayout childAlignment="MiddleCenter" spacing="300">
                    <Button id="charTomBtn"        width="2700" height="700" sprite="RectButton" onClick="selectCharacter(tom-bombadil)"><Text class="btnText" fontSize="155">Tom Bombadil</Text></Button>
                    <Button id="charSarumanBtn"    width="2700" height="700" sprite="RectButton" onClick="selectCharacter(saruman)"><Text class="btnText" fontSize="170">Saruman</Text></Button>
                </HorizontalLayout>
                <HorizontalLayout childAlignment="MiddleCenter" spacing="300">
                    <Button id="charElrondBtn"     width="2700" height="700" sprite="RectButton" onClick="selectCharacter(elrond)"><Text class="btnText" fontSize="170">Elrond</Text></Button>
                    <Button id="charSmaugBtn"      width="2700" height="700" sprite="RectButton" onClick="selectCharacter(smaug)"><Text class="btnText" fontSize="170">Smaug</Text></Button>
                </HorizontalLayout>
                <HorizontalLayout childAlignment="MiddleCenter" spacing="300">
                    <Button id="charSauronBtn"     width="2700" height="700" sprite="RectButton" onClick="selectCharacter(sauron)"><Text class="btnText" fontSize="170">Sauron</Text></Button>
                    <Button id="charGandalfBtn"    width="2700" height="700" sprite="RectButton" onClick="selectCharacter(gandalf)"><Text class="btnText" fontSize="170">Gandalf</Text></Button>
                </HorizontalLayout>
                <HorizontalLayout childAlignment="MiddleCenter" spacing="300">
                    <Button id="charEowynBtn"      width="2700" height="700" sprite="RectButton" onClick="selectCharacter(eowyns-stew)"><Text class="btnText" fontSize="155">Eowyn's Stew</Text></Button>
                    <Button id="charRandomBtn"     width="2700" height="700" sprite="RectButton" onClick="selectCharacter(random)"><Text class="btnText" fontSize="170">Random</Text></Button>
                </HorizontalLayout>
            </VerticalLayout>
        </Panel>
        <Panel>
            <Button id="mainBtn" class="mainBtn" offsetXY="0 -500" onClick="nextPage">
                <Text id="mainBtnText" class="btnText">Confirm</Text>
            </Button>
        </Panel>
        </VerticalLayout>
    </Panel>

    <Panel id="languageList" active="false" hideAnimation="FadeOut" showAnimation="SlideIn_Right" showAnimationDuration="1">
        <Panel offsetXY="0 -1000" height="800" color="rgba(0 0 0 0.66)" rectAlignment="UpperCenter">
            <Text id="langTitle" class="title">Language:</Text>
        </Panel>
        <Panel padding="2000 2000 1800 2380" childAlignment="UpperCenter">
        <VerticalLayout spacing="400" childAlignment="UpperCenter">
        <Panel padding="0 0 400 0">
            <HorizontalLayout spacing="1200">
            <VerticalLayout>
                <Panel>
                    <Button id="en" icon="en_icon" class="currentLangBtn" text="English">
                        <Text id="enLabel" color="#FAC51C" class="langName">English</Text>
                    </Button>
                </Panel>
                <Panel>
                    <Button id="ua" icon="ua_icon" class="langBtn" text="Українська">
                        <Text id="uaLabel" class="langName">Українська</Text>
                    </Button>
                </Panel>
                <Panel>
                    <Button id="fr" icon="fr_icon" class="langBtn" text="Français">
                        <Text id="frLabel" class="langName">Français</Text>
                    </Button>
                </Panel>
                <Panel>
                    <Button id="it" icon="it_icon" class="langBtn" text="Italiano">
                        <Text id="itLabel" class="langName">Italiano</Text>
                    </Button>
                </Panel>
                <Panel>
                    <Button id="ja" icon="ja_icon" class="langBtn" text="日本語">
                        <Text id="jaLabel" class="langName">日本語</Text>
                    </Button>
                </Panel>
            </VerticalLayout>
            <VerticalLayout>
                <Panel>
                    <Button id="de" icon="de_icon" class="langBtn" text="Deutsch">
                        <Text id="deLabel" class="langName">Deutsch</Text>
                    </Button>
                </Panel>
                <Panel>
                    <Button id="pl" icon="pl_icon" class="langBtn" text="Polski">
                        <Text id="plLabel" class="langName">Polski</Text>
                    </Button>
                </Panel>
                <Panel>
                    <Button id="es" icon="es_icon" class="langBtn" text="Español">
                        <Text id="esLabel" class="langName">Español</Text>
                    </Button>
                </Panel>
                <Panel>
                    <Button id="nl" icon="nl_icon" class="langBtn" text="Nederlands">
                        <Text id="nlLabel" class="langName">Nederlands</Text>
                    </Button>
                </Panel>
                <Panel>
                    <Button id="ko" icon="ko_icon" class="langBtn" text="한국어">
                        <Text id="koLabel" class="langName">한국어</Text>
                    </Button>
                </Panel>
            </VerticalLayout>
            </HorizontalLayout>
        </Panel>
        <Panel>
            <Button id="langBtn" class="mainBtn" offsetXY="0 -500" onClick="confirmLanguage()">
                <Text id="langBtnText" class="btnText">Confirm</Text>
            </Button>
        </Panel>
        </VerticalLayout>
        </Panel>
    </Panel>

    <Panel id="gameOver" active="false" hideAnimation="FadeOut" showAnimation="FadeIn">
        <Image color="rgba(0, 0, 0, 0)"/>
        <Panel offsetXY="0 -1000" height="800" color="rgba(0 0 0 0.66)" rectAlignment="UpperCenter">
            <Text id="leaderboardTitle" class="title">Leaderbord</Text>
        </Panel>
        <VerticalLayout padding="2000 2000 2500 2500" childAlignment="UpperCenter">
            <Panel>
                <InputField id="comment" onEndEdit="updateStatsComment" width="6800" height="2000" caretWidth="32" lineType="MultiLineSubmit" fontSize="280" selectionColor="#FAC51C" colors="rgba(0,0,0,0.8)|rgba(0,0,0,0.8)|rgba(0,0,0,0.8)|rgba(0,0,0,0.4)" font="Aniron" textColor="White" placeholder="(Optional comment)" characterLimit="60"/>
            </Panel>
            <Panel>
                <Button class="mainBtn" onClick="sendStats">
                    <Text id="sendStatsBtn" class="btnText">Send Stats</Text>
                </Button>
            </Panel>
        </VerticalLayout>
        <Panel>
            <Button width="2200" height="500" color="rgba(0,0,0,0)" offsetXY="0 -2500" onClick="closeStats">
                <Text id="noThanksText" class="anironLabel" color="rgba(0.9,0.9,0.9, 0.7)" fontSize="200" fontStyle="Italic">No, thanks</Text>
            </Button>
        </Panel>
    </Panel>
</Panel>
]]

local SELECTOR_GUID = "08097a"

-- Language handling
local langLoading = false
local selectedLang = "en"
local comment = nil
local rules = nil
local alliesRules = nil

local setup = {
    ["shire"] = true,
    ["grond"] = true,
    ["allies"] = false,
    ["sfx"] = true,
    ["solo"] = false,
    ["botSide"] = "Red",
    ["botCharacter"] = DEFAULT_CHARACTER,
}

local CHARACTER_MAP = {
    ["witch-king"]  = "Witch-King",
    ["galadriel"]   = "Galadriel",
    ["tom-bombadil"]= "Tom Bombadil",
    ["saruman"]     = "Saruman",
    ["elrond"]      = "Elrond",
    ["smaug"]       = "Smaug",
    ["sauron"]      = "Sauron",
    ["gandalf"]     = "Gandalf",
    ["eowyns-stew"] = "Eowyn's Stew",
}
local CHARACTER_IDS = {"witch-king","galadriel","tom-bombadil","saruman","elrond","smaug","sauron","gandalf","eowyns-stew"}
local selectedCharBtn = nil  -- legacy, kept for safety

local CHARACTER_FACE_URL  = "https://steamusercontent-a.akamaihd.net/ugc/20923624575633344/94E738CF39B3430EA6B7BDC4CD968FF5E4AAA3BD/"
local CHARACTER_BACK_URL  = "https://steamusercontent-a.akamaihd.net/ugc/20923624575633908/BAC94B7C8E6FB76C87F75A2EC1D83B891F78F878/"
local RANDOM_CARD_URL     = "https://steamusercontent-a.akamaihd.net/ugc/17675952294021983836/E8543EDF0FA9AA3ADDFE85343AF5E32DBCB83312/"
local CHAR_DECK_ID        = 83
local RANDOM_DECK_ID      = 84
local CHARACTER_CARD_INDEX = {
    ["witch-king"]   = 0, ["galadriel"]   = 1, ["tom-bombadil"] = 2,
    ["saruman"]      = 3, ["elrond"]      = 4, ["smaug"]        = 5,
    ["sauron"]       = 6, ["gandalf"]     = 7, ["eowyns-stew"]  = 8,
}
local charCardObjs        = {}
local selectedCharCardObj = nil

local soloPage = 0  -- 0=gameMode, 1=sideSelector, 2=characterSelector

local pageIndex = 1
local mainButton = "CONFIRM"
local pages = {
    { title = "PROMO_TILES", id = "promoTiles" },
    { title = "GAME_MODE",   id = "gameMode" },
    { title = "EXPANSIONS",  id = "expansions" },
}

function onLoad()
    self.setLock(true)
    self.interactable = false

    self.UI.setXml(GAME_MENU_XML)

    rules = getObjectFromGUID(Global.getVar("RULES_GUID"))
    if not rules then print("Rules not found") return end

    alliesRules = getObjectFromGUID(Global.getVar("ALLIES_RULES_GUID"))
    if not alliesRules then print("Allies Rules not found") return end

    Wait.condition(initializeLanguage, function() return not self.UI.loading end)
end


-- Initialize language system
function initializeLanguage()
    -- Set default language from Global if available
    local currentLang = Global.getVar("LANG")
    if currentLang and loc.isSupported(currentLang) then
        selectedLang = currentLang

        -- Set current language button as selected
        self.UI.setAttribute(selectedLang, "color", "White")
        self.UI.setAttribute(selectedLang .. "Label", "color", "#FAC51C")
        self.UI.setAttribute(selectedLang, "class", "currentLangBtn")

        -- Update language icon
        self.UI.setAttribute("langIcon", "sprite", selectedLang .. "_icon")
    end
    -- Set up initial UI text
    updateUIText(selectedLang)
end

function nextPage(player, input)
    if input ~= "-1" then return end

    pageIndex = math.min(pageIndex + 1, #pages)

    self.UI.setAttribute("setupTitle", "text", loc.get(pages[pageIndex].title, Global.getVar("LANG")))
    self.UI.hide(pages[pageIndex - 1].id)
    self.UI.show(pages[pageIndex].id)

    if pageIndex == 2 then
        -- Game mode page: mode buttons handle navigation, hide main button
        self.UI.hide("mainBtn")
        self.UI.show("backBtn")
    end
    if pageIndex == #pages then
        mainButton = "START_GAME"
        self.UI.setAttribute("mainBtn", "onClick", "setupChapter")
        self.UI.setAttribute("mainBtnText", "text", loc.get(mainButton, Global.getVar("LANG")))
        self.UI.show("mainBtn")
    end
end

function prevPage(player, input)
    if input ~= "-1" then return end

    -- Handle solo sub-pages before normal page navigation
    if soloPage == 2 then
        destroyCharacterCards()
        self.UI.show("sideSelector")
        self.UI.setAttribute("setupTitle", "text", "Choose a side:")
        soloPage = 1
        return
    elseif soloPage == 1 then
        self.UI.hide("sideSelector")
        self.UI.show("gameMode")
        self.UI.setAttribute("setupTitle", "text", loc.get(pages[pageIndex].title, Global.getVar("LANG")))
        self.UI.hide("mainBtn")
        soloPage = 0
        return
    end

    pageIndex = math.max(1, pageIndex - 1)

    self.UI.setAttribute("setupTitle", "text", loc.get(pages[pageIndex].title, Global.getVar("LANG")))
    self.UI.hide(pages[pageIndex + 1].id)
    self.UI.show(pages[pageIndex].id)

    if pageIndex == 2 then
        -- Back to game mode: hide main button again
        self.UI.hide("mainBtn")
    else
        mainButton = "CONFIRM"
        self.UI.setAttribute("mainBtn", "onClick", "nextPage")
        self.UI.setAttribute("mainBtnText", "text", loc.get(mainButton, Global.getVar("LANG")))
        self.UI.show("mainBtn")
    end
    if pageIndex == 1 then
        self.UI.hide("backBtn")
    end
end

function setupChapter(color, input)
    if input ~= "-1" then return end

    if selectedCharCardObj then
        selectedCharCardObj.highlightOff()
        Global.setVar("botCharacterCardGUID", selectedCharCardObj.getGUID())
    end
    for _, obj in pairs(charCardObjs) do
        if obj and obj ~= selectedCharCardObj then obj.destruct() end
    end
    charCardObjs = {}

    destroySelector()
    hideSetup()

    Global.UI.show("switchHUD")
    Global.UI.show("HUD")

    Global.setTable("game", {
        chapterCount = 1,
        currentPlayer = 1,
        shire = setup["shire"],
        grond = setup["grond"],
        allies = not setup["solo"] and setup["allies"],
        sfx = setup["sfx"],
        solo = setup["solo"],
        botSide = setup["botSide"],
        botCharacter = setup["botCharacter"],
        winner = "",
        condition = "",
        startTime = os.time(),
    })

    Wait.condition(function()
        MusicPlayer.repeat_track = true
        MusicPlayer.play()
    end, function() return MusicPlayer.loaded end)
    startLuaCoroutine(Global, "startNewChapterCoroutine")
end

function langHover(player, input, lang)
    if not lang then return end

    self.UI.setAttribute(lang .. "Label", "color", "#FAC51C")
    self.UI.setAttribute(lang, "color", "rgba(0, 0, 0, 0.3)")
end

function langUnhover(player, input, lang)
    if not lang then return end

    self.UI.setAttribute(lang .. "Label", "color", "White")
    self.UI.setAttribute(lang, "color", "")
end

function showLanguageList()
    if langLoading then return end

    local lang = Global.getVar("LANG")
    self.UI.hide("setup")
    self.UI.show("languageList")
    --self.UI.setAttribute("mainBtnText", "text", loc.get("CONFIRM", lang))
end

function selectLanguage(player, button, lang)
    if button ~= "-1" or lang == selectedLang then return end

    -- Update previous selected language UI
    self.UI.setAttribute(selectedLang, "color", "")
    self.UI.setAttribute(selectedLang .. "Label", "color", "White")
    self.UI.setClass(selectedLang, "langBtn")

    -- Update new selected language UI
    self.UI.setAttribute(lang, "color", "White")
    self.UI.setAttribute(lang .. "Label", "color", "#FAC51C")
    self.UI.setClass(lang, "currentLangBtn")

    selectedLang = lang
end

function confirmLanguage(player, button)
    if button ~= "-1" then return end

    self.UI.hide("languageList")
    self.UI.show("setup")
    setLanguage(selectedLang)
end

-- Update UI text with localized strings based on the language
function updateUIText(lang)
    -- Main menu UI elements
    self.UI.setAttribute("sfxText", "text", string.format("%s: %s", loc.get("settings.sfx", lang), (setup.sfx and "ON" or "OFF")))
    self.UI.setAttribute("setupTitle", "text", loc.get(pages[pageIndex].title, lang) .. ":")
    self.UI.setAttribute("shireLabel", "text", loc.get("landmarks.The Shire", lang))
    self.UI.setAttribute("grondLabel", "text", loc.get("landmarks.Grond", lang))
    self.UI.setAttribute("alliesLabel", "text", loc.get("ALLIES", lang))
    self.UI.setAttribute("mainBtnText", "text", loc.get(mainButton, lang))

    -- Language selection UI elements
    self.UI.setAttribute("langTitle", "text", loc.get("LANGUAGE", lang) .. ":")
    self.UI.setAttribute("langBtnText", "text", loc.get("CONFIRM", lang))
    self.UI.setAttribute("langIcon", "sprite", lang .. "_icon")

    -- Statistics and leaderboard UI elements
    self.UI.setAttribute("leaderboardTitle", "text", loc.get("LEADERBOARD", lang))
    self.UI.setAttribute("sendStatsBtn", "text", loc.get("SEND_STATS", lang))
    self.UI.setAttribute("noThanksText", "text", loc.get("NO_THANKS", lang))

    -- Global UI elements
    Global.UI.setAttribute("endTurnText", "text", loc.get("END_TURN", lang))
end

local function setCustomImageSource(target, imageUrl)
    if not target or not target["CustomImage"] or not imageUrl then return end

    target["CustomImage"].ImageURL = imageUrl
    target["CustomImage"].ImageSecondaryURL = imageUrl
end

local function setObjectAndStateNames(data, name)
    if not name then return end

    data.Nickname = name

    local states = data["States"]
    if not states then return end

    for _, state in pairs(states) do
        state.Nickname = name
    end
end

local function replaceObjectFromData(object, data, name)
    object.destruct()

    local newObject = spawnObjectData({data = data})
    if name then
        newObject.setName(name)
    end

    return newObject
end

function updateSources(lang)
    local defaultLang = loc.default or "en"
    local helpsheetSources = loc.get("sources.HELPSHEET", lang)
    local helpsheetName = loc.get("HELPSHEET", lang)
    local raceEffectsName = loc.get("RACE_EFFECTS", lang)
    local alliesSheetSources = loc.get("sources.ALLIES_SHEET", lang)
    local alliesSheetNames = loc.get("ALLIES_SHEET", lang)
    local defaultAlliesSheetSources = loc.get("sources.ALLIES_SHEET", defaultLang)
    local defaultAlliesSheetNames = loc.get("ALLIES_SHEET", defaultLang)
    local rulesSource = loc.get("sources.RULES", lang)
    local alliesRulesSource = loc.get("sources.ALLIES_RULES", lang)

    -- Update helpsheets for the new language
    local helpsheets = getObjectsWithTag("Helpsheet")
    for _, helpsheet in ipairs(helpsheets) do
        local data = helpsheet.getData()
        local currentStateId = helpsheet.getStateId()
        local otherStateId = currentStateId == 1 and 2 or 1
        local otherState = data["States"] and data["States"][otherStateId]

        -- Update image URLs for both states
        setCustomImageSource(data, helpsheetSources[currentStateId])
        setCustomImageSource(otherState, helpsheetSources[otherStateId])

        if otherState then
            otherState.Nickname = raceEffectsName
        end

        -- Replace the helpsheet with updated version
        helpsheet = replaceObjectFromData(helpsheet, data, helpsheetName)
    end

    -- Update allies player aid for the new language
    local alliesSheets = getObjectsWithTag("Allies Sheet")
    for _, sheet in ipairs(alliesSheets) do
        local data = sheet.getData()
        local index = sheet.getStateId()
        local faction = sheet.getGMNotes()
        local sheetSources = alliesSheetSources[faction] or defaultAlliesSheetSources[faction]
        local sheetName = alliesSheetNames[faction] or defaultAlliesSheetNames[faction] or "Allies Sheet"
        local states = data["States"] or {}

        setObjectAndStateNames(data, sheetName)

        if sheetSources and sheetSources[index] then
            setCustomImageSource(data, sheetSources[index])

            for stateId, imageUrl in ipairs(sheetSources) do
                if stateId ~= index and states[stateId] then
                    setCustomImageSource(states[stateId], imageUrl)
                end
            end
        end

        -- Replace the sheet with updated version
        sheet = replaceObjectFromData(sheet, data, sheetName)
    end

    -- Update rules PDF for the new language
    if rules then
        local data = rules.getData()
        if data["CustomPDF"].PDFUrl ~= rulesSource then
            data["CustomPDF"].PDFUrl = rulesSource
            rules = replaceObjectFromData(rules, data, loc.get("RULES", lang))
        end
    end
    if alliesRules then
        local data = alliesRules.getData()
        if data["CustomPDF"].PDFUrl ~= alliesRulesSource then
            data["CustomPDF"].PDFUrl = alliesRulesSource
            alliesRules = replaceObjectFromData(alliesRules, data, loc.get("ALLIES_RULES", lang))
        end
    end
end

function setLanguage(lang)
    if lang == Global.getVar("LANG") or langLoading then return end

    -- Validate language support
    if not loc.isSupported(lang) then
        printToAll("Language " .. lang .. " is not supported", colors["Red"])
        return
    end

    langLoading = true

    -- Update all UI text elements
    updateUIText(lang)

    -- Set global language variable
    Global.setVar("LANG", lang)

    -- Update rules, helpsheet sources
    updateSources(lang)

    Wait.condition(function ()
        langLoading = false
        broadcastToAll("[i]" .. loc.get("LANG_CHANGED", lang) .. "[/i]", {r=0.75, g=0.75, b=0.75})
    end, function()
        return not (rules and rules.loading_custom) and not self.UI.loading
    end)
end

function changeLanguage(lang)
    if not loc.isSupported(lang) then
        return false, "Language not available"
    end

    setLanguage(lang)
    return true
end

function showStats()
    self.UI.show("gameOver")
    local pos = self.getPosition()
    Wait.time(function ()
        self.setPositionSmooth({pos[1], 1.8, pos[3]}, false, false)
    end, 0.5)
end

function updateStatsComment(player, comment_)
    comment = comment_
end

function sendStats()
    if #getSeatedPlayers() < 2 then
        broadcastToAll("Stats not sent, not all players at the table", "Red")
        return
    end

    local stats = require("stats")
    if not stats.send(comment) then return end

    self.destruct()
    Global.call("setChapterCardsLock", false)
end

function hideSetup()
    self.UI.hide("setup")
    Wait.time(function ()
        self.setPositionSmooth(self.getPosition() - Vector(0, 4.7, 0), false, false)
    end, 0.3)
end

function destroySelector()
    --local selector = getObjectsWithTag("Side Selector")
    local selector = getObjectFromGUID(SELECTOR_GUID)
    if not selector or selector == nil then return end
    selector.destruct()
end

function closeStats()
    self.destruct()

    Global.call("setChapterCardsLock", false)
end

function switchOption(player, opt)
    local lang = Global.getVar("LANG")
    local btnId = opt .. "Text"
    if setup[opt] then
        setup[opt] = false
        self.UI.setAttribute(btnId, "text", string.format("%s: OFF", loc.get("settings." .. opt, lang)))
    else
        setup[opt] = true
        self.UI.setAttribute(btnId, "text", string.format("%s: ON", loc.get("settings." .. opt, lang)))
    end
end

function switchExpansion(player, name)
    local btnId = name .. "Btn"
    if setup[name] then
        setup[name] = false
        self.UI.setAttribute(btnId, "sprite", name .. "_disabled")
    else
        setup[name] = true
        self.UI.setAttribute(btnId, "sprite", name)
    end
end

function selectMode(player, mode)
    if mode == "solo" then
        setup["solo"] = true
        self.UI.hide("gameMode")
        self.UI.show("sideSelector")
        self.UI.setAttribute("setupTitle", "text", "Choose a side:")
        soloPage = 1
        -- Show start button for solo sub-page progression
        mainButton = "START_GAME"
        self.UI.setAttribute("mainBtn", "onClick", "setupChapter")
        self.UI.setAttribute("mainBtnText", "text", loc.get(mainButton, Global.getVar("LANG")))
        self.UI.show("mainBtn")
    else
        setup["solo"] = false
        soloPage = 0
        -- Advance directly to expansions (allies) page
        pageIndex = #pages
        self.UI.hide("gameMode")
        self.UI.show("expansions")
        self.UI.setAttribute("setupTitle", "text", loc.get(pages[pageIndex].title, Global.getVar("LANG")))
        mainButton = "START_GAME"
        self.UI.setAttribute("mainBtn", "onClick", "setupChapter")
        self.UI.setAttribute("mainBtnText", "text", loc.get(mainButton, Global.getVar("LANG")))
        self.UI.show("mainBtn")
    end
end

function selectSide(player, side)
    local humanColor = side == "fellowship" and "Yellow" or "Red"
    setup["botSide"] = side == "fellowship" and "Red" or "Yellow"

    local seated = getSeatedPlayers()
    if #seated > 0 and seated[1] ~= humanColor then
        Player[seated[1]].changeColor(humanColor)
    end

    if side == "fellowship" then
        self.UI.setAttribute("sideFellowshipBtn", "color", "rgba(250,197,28,0.85)")
        self.UI.setAttribute("sideSauronBtn",     "color", "rgba(255,255,255,0.35)")
    else
        self.UI.setAttribute("sideSauronBtn",     "color", "rgba(250,197,28,0.85)")
        self.UI.setAttribute("sideFellowshipBtn", "color", "rgba(255,255,255,0.35)")
    end

    self.UI.hide("sideSelector")
    self.UI.setAttribute("setupTitle", "text", "Select opponent:")
    soloPage = 2
    spawnCharacterCards()
end

function spawnCharacterCards()
    local baseX, baseY, baseZ = 0, 2.1, -22
    local colGap, rowGap = 4.2, 7
    charCardObjs        = {}
    selectedCharCardObj = nil
    local btnScript = 'function onLoad() self.createButton({click_function="clickCard",function_owner=self,label="",position={0,0.1,0},width=1800,height=2600,color={0,0,0,0},tooltip=self.getName()}) end function clickCard() Global.call("onCharacterCardClick",self.getGMNotes()) end'
    local allCards = {}
    for _, k in ipairs(CHARACTER_IDS) do table.insert(allCards, k) end
    table.insert(allCards, 5, "random")  -- end of second (bottom) row
    for i, charKey in ipairs(allCards) do
        local row = i <= 5 and 0 or 1
        local col = i <= 5 and (i - 1) or (i - 6)
        local x   = baseX + (col - 2) * colGap
        local z   = baseZ + row * rowGap
        local data
        if charKey == "random" then
            data = {
                Name     = "Card",
                GMNotes  = "random",
                Nickname = "Random",
                CardID   = RANDOM_DECK_ID * 100,
                CustomDeck = {
                    [tostring(RANDOM_DECK_ID)] = {
                        FaceURL=RANDOM_CARD_URL, BackURL=CHARACTER_BACK_URL,
                        NumWidth=1, NumHeight=1,
                        BackIsHidden=true, UniqueBack=false, Type=0,
                    }
                },
                Locked    = true,
                LuaScript = btnScript,
                Transform = {posX=x, posY=baseY, posZ=z, rotX=0, rotY=180, rotZ=0, scaleX=2, scaleY=1, scaleZ=2},
            }
        else
            local pos = CHARACTER_CARD_INDEX[charKey]
            data = {
                Name     = "Card",
                GMNotes  = charKey,
                Nickname = CHARACTER_MAP[charKey],
                CardID   = CHAR_DECK_ID * 100 + pos,
                CustomDeck = {
                    [tostring(CHAR_DECK_ID)] = {
                        FaceURL=CHARACTER_FACE_URL, BackURL=CHARACTER_BACK_URL,
                        NumWidth=3, NumHeight=3,
                        BackIsHidden=true, UniqueBack=false, Type=0,
                    }
                },
                Locked    = true,
                LuaScript = btnScript,
                Transform = {posX=x, posY=baseY, posZ=z, rotX=0, rotY=180, rotZ=0, scaleX=2, scaleY=1, scaleZ=2},
            }
        end
        charCardObjs[charKey] = spawnObjectData({data = data})
    end
    self.setScale({11, 1, 11})
    local p = self.getPosition()
    self.setPosition({p.x, p.y, p.z - 3})
    self.UI.setAttribute("mainBtn", "offsetXY", "0 -1900")
    Wait.time(function() selectCharacterFromCard(setup["botCharacter"]) end, 0.6)
end

function destroyCharacterCards()
    for _, obj in pairs(charCardObjs) do
        if obj then obj.destruct() end
    end
    charCardObjs        = {}
    selectedCharCardObj = nil
    self.setScale({8.256, 1, 8.256})
    local p = self.getPosition()
    self.setPosition({p.x, p.y, p.z + 3})
    self.UI.setAttribute("mainBtn", "offsetXY", "0 -500")
end

function selectCharacterFromCard(charKey)
    -- accept display names (e.g., "Witch-King") as well as charKeys ("witch-king")
    if charKey ~= "random" and not charCardObjs[charKey] then
        for k, v in pairs(CHARACTER_MAP) do
            if v == charKey then charKey = k; break end
        end
    end
    if charKey == "random" then
        charKey = CHARACTER_IDS[math.random(#CHARACTER_IDS)]
    end
    if selectedCharCardObj then
        local p = selectedCharCardObj.getPosition()
        selectedCharCardObj.setPositionSmooth({p.x, 2.1, p.z}, false, false)
        selectedCharCardObj.highlightOff()
    end
    setup["botCharacter"] = CHARACTER_MAP[charKey] or DEFAULT_CHARACTER
    selectedCharCardObj   = charCardObjs[charKey]
    if selectedCharCardObj then
        local p = selectedCharCardObj.getPosition()
        selectedCharCardObj.setPositionSmooth({p.x, 2.8, p.z}, false, false)
        selectedCharCardObj.highlightOn({1.0, 0.1, 0.1})
    end
end

function highlightCharBtn(charName)
    -- Clear previous highlight
    if selectedCharBtn then
        self.UI.setAttribute(selectedCharBtn, "color", "rgba(255,255,255,0.35)")
    end
    -- Find the button id for this character name
    for key, name in pairs(CHARACTER_MAP) do
        if name == charName then
            local btnId = "char" .. key:gsub("^%l", string.upper):gsub("%-(%l)", string.upper) .. "Btn"
            -- Build btn id from key: witch-king→charWitchKingBtn etc.
            local idMap = {
                ["witch-king"]   = "charWitchKingBtn",
                ["galadriel"]    = "charGaladrielBtn",
                ["tom-bombadil"] = "charTomBtn",
                ["saruman"]      = "charSarumanBtn",
                ["elrond"]       = "charElrondBtn",
                ["smaug"]        = "charSmaugBtn",
                ["sauron"]       = "charSauronBtn",
                ["gandalf"]      = "charGandalfBtn",
                ["eowyns-stew"]  = "charEowynBtn",
                ["random"]       = "charRandomBtn",
            }
            selectedCharBtn = idMap[key]
            break
        end
    end
    if selectedCharBtn then
        self.UI.setAttribute(selectedCharBtn, "color", "rgba(250,197,28,0.85)")
    end
end

function selectCharacter(player, charKey)
    local idMap = {
        ["witch-king"]   = "charWitchKingBtn",
        ["galadriel"]    = "charGaladrielBtn",
        ["tom-bombadil"] = "charTomBtn",
        ["saruman"]      = "charSarumanBtn",
        ["elrond"]       = "charElrondBtn",
        ["smaug"]        = "charSmaugBtn",
        ["sauron"]       = "charSauronBtn",
        ["gandalf"]      = "charGandalfBtn",
        ["eowyns-stew"]  = "charEowynBtn",
        ["random"]       = "charRandomBtn",
    }

    -- Clear old highlight
    if selectedCharBtn then
        self.UI.setAttribute(selectedCharBtn, "color", "rgba(255,255,255,0.35)")
    end

    if charKey == "random" then
        local pick = CHARACTER_IDS[math.random(#CHARACTER_IDS)]
        setup["botCharacter"] = CHARACTER_MAP[pick]
        selectedCharBtn = "charRandomBtn"
        self.UI.setAttribute("charRandomBtn", "color", "rgba(250,197,28,0.85)")
    else
        setup["botCharacter"] = CHARACTER_MAP[charKey] or DEFAULT_CHARACTER
        selectedCharBtn = idMap[charKey]
        if selectedCharBtn then
            self.UI.setAttribute(selectedCharBtn, "color", "rgba(250,197,28,0.85)")
        end
    end
end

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
return __bundle_require("__root")