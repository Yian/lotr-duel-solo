local players = require("players")
local middleearth = require("middleearth")
local sounds = require("sounds")
local loc = require("localization")

local region = ""
local conflict = false

function onLoad()
    region = self.getName()
    self.UI.setXml([[
        <Panel id="battleBtn" active="false" animationDuration="0.1" showAnimation="FadeIn" hideAnimation="FadeOut" position="0 0 50" width="5000" height="5000" scale="0.02 0.02 0.02">
            <Button onClick="startBattle" sprite="Battle" offsetXY="1680 -380" width="1400" height="2248" rectAlignment="MiddleRight"/>
        </Panel>
    ]])
end

function startBattle(player, input)
    if input ~= "-1" then return end
    local colors = require("colors")
    local lang = Global.getVar("LANG") or "en"
    -- Get all units for both sides
    local units = {
        fellowship = getPlayerUnits("Fellowship"),
        sauron = getPlayerUnits("Sauron")
    }

    local fellowshipCount = #units.fellowship
    local sauronCount = #units.sauron

    local fallenCount = math.min(fellowshipCount, sauronCount)

    for i = 1, fallenCount do
        for _, side in pairs(units) do
            local unit = side[i]
            local pos = unit.getTable('slotPos')

            if not pos then unit.destruct() break end

            unit.setRotation({0, 180, 0})
            unit.setPosition(pos)
        end
    end

    conflict = false
    self.UI.hide('battleBtn')

    local winner = fellowshipCount > sauronCount and "Fellowship" or "Sauron"
    local msg = string.format("[%s]" .. loc.get("BATTLE_WIN", lang) .. "[-]", colors.cards["Red"], loc.get("players." .. winner, lang), loc.get("regions." .. region, lang))

    if fellowshipCount == sauronCount then
        --A draw in the battle for [b]%s[/b]!
        local regionName = loc.get("regions", lang)[region]
        if lang == "ua" then regionName = regionName .. "i" end
        msg = string.format("[%s]" .. loc.get("BATTLE_DRAW", lang) .. "[-]", colors.cards["Red"], regionName)
    end

    getObjectFromGUID(middleearth[self.getGUID()].effect).AssetBundle.playTriggerEffect(0)
    sounds.play("Battle")
    broadcastToAll(msg)
end

function onObjectEnterZone(zone, obj)
    if zone ~= self or Global.getTable("game").chapterCount == 0 then return end

    local owner = obj.getName():match("^(%S+)")
    local color = players.getSideColor(owner)

    Global.call('onPlayerConquerRegion', {color = color, region = region})

    if obj.hasTag("Fortress") then
        Global.call('onPlayerBuildFort', {color = color, region = region})
        return
    end

    if not conflict and hasConflict() then conflict = true self.UI.show('battleBtn') end
end

function onObjectLeaveZone(zone, obj)
    if zone ~= self or Global.getTable("game").chapterCount == 0 then return end

    local owner = obj.getName():match("^(%S+)")
    local color = players.getSideColor(owner)

    if obj.hasTag("Fortress") then
        Global.call('onPlayerRemoveFort', {color = color, region = region})
    end

    if conflict and not hasConflict() then conflict = false self.UI.hide('battleBtn') end

    local unitsCount = getPlayerUnitsCount(owner)
    if unitsCount > 0 then return end

    Global.call('onPlayerLoseRegion', {color = color, region = region})
end

function getConflict()
    return conflict
end

function hasConflict()
    local fellow = false
    local sauron = false

    for _, obj in ipairs(self.getObjects()) do
        if obj.hasTag("Unit") then
            if obj.hasTag("Fellowship") then
                fellow = true
            elseif obj.hasTag("Sauron") then
                sauron = true
            end
            if fellow and sauron then return true end
        end
    end
    return fellow and sauron
end

function getPlayerUnits(playerName)
    local units = {}
    for _, obj in ipairs(self.getObjects()) do
        if obj.hasTag("Unit") and obj.hasTag(playerName) then
            table.insert(units, obj)
        end
    end
    return units
end

function getPlayerUnitsCount(playerName)
    local count = 0
    for _, obj in ipairs(self.getObjects()) do
        if obj.hasTag(playerName) then
            count = count + 1
        end
    end
    return count
end