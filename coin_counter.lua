local xml = [[
<Defaults>
    <Text class="counterText" font="Ringbearer" color="#79443B" outline="Black" outlineSize="4" fontStyle="Bold" fontSize="380"/>
    <Text class="label" color="#EABB2C" fontSize="280"/>
    <Button width="240" height="300" color=""/>
</Defaults>
<Panel position="0 0 -50" width="500" height="500" rotation="0 0 180" rectAlignment="MiddleCenter">
    <Panel id="coinCounterPanel" rectAlignment="MiddleCenter" color="rgba(1 0 0 0)">
        <Panel>
            <Button id="coinMinus" onClick="manageCoin"></Button>
        </Panel>
        <Panel>
            <Text id="coinCounter" class="counterText">2</Text>
        </Panel>
    </Panel>
</Panel>
]]

local loc = require("localization")
local colors = require("colors")
local sounds = require("sounds")
local players = require("players")

local CHEST_GUID = "7406d0"
local chest = nil
local owner = nil

local clickStreak = 0
local streakTimer = nil
local totalCount = 0


function onLoad()
    self.UI.setXml(xml)
    owner = self.getGMNotes()
    chest = getObjectFromGUID(CHEST_GUID)

    Wait.condition(function ()
        Wait.condition(function() end, function() return updateCounter(self.getQuantity()) end)
    end, function() return self.UI.loading end)
end

local function logCoinAction(actionType)
    if not Global.getVar('LOGGING') then return end
    local lang = Global.getVar("LANG")
    if streakTimer then
        Wait.stop(streakTimer)
        streakTimer = nil
    end

    clickStreak = clickStreak + 1
    totalCount = totalCount + 1

    streakTimer = Wait.time(function()
        local color = actionType == "gain" and colors["Yellow"] or colors["Light Red"]
        local message = clickStreak > 1
            and string.format(loc.get("coins." .. actionType .. ".PLURAL", lang), loc.get("players." .. owner, lang), totalCount)
            or string.format(loc.get("coins." .. actionType .. ".SINGULAR", lang), loc.get("players." .. owner, lang))

        printToAll(message, color)
        sounds.play("Coin")

        clickStreak = 0
        totalCount = 0
        streakTimer = nil
    end, 0.3)
end

-- Validate player permission
local function canPlayerAccessCoins(player)
    if owner ~= players.getSideByColor(player.color) then
        local lang = Global.getVar("LANG") or "en"
        printToColor(loc.get("CANT_GO_THROUGH_POUCHES", lang), player.color, colors["Red"])
        return false
    end
    return true
end

function tryObjectEnter(object)
    if not self.hasMatchingTag(object) then return false end
    updateCounter(self.getQuantity() + 1)
    logCoinAction("gain")
    return true
end

function onObjectLeaveContainer(container)
    if container ~= self then return end
    updateCounter(self.getQuantity())
    logCoinAction("spend")
end

function showCounter()
    Wait.time(function()
        self.UI.show("coinCounterPanel")
        self.interactable = true
    end, 0.1)
end

function updateCounter(quantity)
    local fontSize = 380
    if quantity > 9 then fontSize = 300 end
    self.UI.setAttribute("coinCounter", "fontSize", fontSize)
    return self.UI.setAttribute("coinCounter", "text", quantity)
end

function addCoin(player)
    if not canPlayerAccessCoins(player) then return end
    if not chest then return end

    self.putObject(chest.takeObject())
    local count = self.getQuantity()
    updateCounter(count)
    logCoinAction("gain")
end

function removeCoin(player)
    if not canPlayerAccessCoins(player) then return end
    if not chest or self.getQuantity() == 0 then return end

    chest.putObject(self.takeObject())
end

function refreshCounter()
    updateCounter(self.getQuantity())
end

function manageCoin(player, index)
    if index == "-1" then 
        addCoin(player)
    elseif index == "-2" then
        removeCoin(player)
    else return end
end