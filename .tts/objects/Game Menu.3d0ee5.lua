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
