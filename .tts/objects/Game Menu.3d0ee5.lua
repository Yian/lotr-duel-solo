local colors = require("colors")
local loc = require("localization")
local ui = require("ui")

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
    ["botCharacter"] = "Witch-King",
}

local pageIndex = 1
local mainButton = "CONFIRM"
local pages = {
    {
        title = "PROMO_TILES",
        id = "promoTiles",
    },
    {
        title = "EXPANSIONS",
        id = "expansions",
    },
}

function onLoad()
    self.setLock(true)
    self.interactable = false

    rules = getObjectFromGUID(Global.getVar("RULES_GUID"))
    if not rules then print("Rules not found") return end

    alliesRules = getObjectFromGUID(Global.getVar("ALLIES_RULES_GUID"))
    if not alliesRules then print("Allies Rules not found") return end

    -- Initialize the language system after loading
    initializeLanguage()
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

    if pageIndex == #pages then
        mainButton = "START_GAME"
        self.UI.setAttribute("mainBtn", "onClick", "setupChapter")
        self.UI.setAttribute("mainBtnText", "text", loc.get(mainButton, Global.getVar("LANG")))
    end
    if pageIndex == 2 then
        self.UI.show("backBtn")
    end
end

function prevPage(player, input)
    if input ~= "-1" then return end

    pageIndex = math.max(1, pageIndex - 1)

    self.UI.setAttribute("setupTitle", "text", loc.get(pages[pageIndex].title, Global.getVar("LANG")))
    self.UI.hide(pages[pageIndex + 1].id)
    self.UI.show(pages[pageIndex].id)

    if pageIndex < #pages then
        mainButton = "CONFIRM"
        self.UI.setAttribute("mainBtn", "onClick", "nextPage")
        self.UI.setAttribute("mainBtnText", "text", loc.get(mainButton, Global.getVar("LANG")))
    end
    if pageIndex == 1 then
        self.UI.hide("backBtn")
    end
end

function setupChapter(color, input)
    if input ~= "-1" then return end

    destroySelector()
    hideSetup()

    Global.UI.show("switchHUD")
    Global.UI.show("HUD")

    Global.setTable("game", {chapterCount = 1,
        currentPlayer = 1,
        shire = setup["shire"],
        grond = setup["grond"],
        allies = setup["allies"],
        sfx = setup["sfx"],
        winner = "",
        condition = "",
        startTime = os.time(),
        solo = setup["solo"],
        botSide = setup["botSide"],
        botCharacter = setup["botCharacter"],
    })
    if setup["solo"] then
        Global.call("setSoloMode", {enabled = true, botSide = setup["botSide"], character = setup["botCharacter"]})
    end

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
