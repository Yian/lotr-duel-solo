local cast = require("utils.cast")
local loc = require("localization")
local colors = require("colors")

local game = Global.getTable("game")
local lang = ""

local SAURON_COLOR = "Red"
local RETURN_ROTATION = {0, 180, 180}
local NAZGUL_SNAP_DISTANCE = 0.8

lockTarget = nil -- read from other scripts via obj.getVar("lockTarget")

local function isPowerTokenActive()
    return game.chapterCount >= 1 or game.allies
end

local function ensureLang()
    if lang == "" then
        lang = Global.getVar("LANG") or "en"
    end
end

local function isSauronColor(color)
    return color == SAURON_COLOR
end

local function getTokenAmount()
    local quantity = self.getQuantity()
    return quantity == -1 and 1 or quantity
end

local function denyPowerUse(color, pickUpPos, messageKey)
    printToColor(loc.get(messageKey or "CANT_USE_POWER", lang), color, colors["Red"])
    returnPowerToken(pickUpPos)
end

local function setLockedTarget(target)
    if lockTarget and lockTarget ~= target then
        lockTarget.setVar("blocked", false)
    end

    lockTarget = target
    lockTarget.setVar("blocked", true)
end

local function clearLockedTarget()
    if not lockTarget then return end

    lockTarget.setVar("blocked", false)
    lockTarget = nil
end

local function unlockCurrentTargetIfNeeded(currentTarget)
    if not lockTarget or lockTarget == currentTarget then return end

    clearLockedTarget()
end

local function handleMiddleEarthDrop(color, pickUpPos)
    if isSauronColor(color) then return true end

    denyPowerUse(color, pickUpPos)
    return true
end

local function handleBlockedTargetDrop(color, target, pickUpPos, messageKey, accentColor)
    if not isSauronColor(color) then
        denyPowerUse(color, pickUpPos)
        return true
    end

    printToAll(string.format(loc.get(messageKey, lang), accentColor, target.getName()))
    setLockedTarget(target)
    return true
end

local function hasNazgulSnapPoint(nazgul, worldPos)
    local localPos = nazgul.positionToLocal(worldPos)

    return Global.call("getClosestSnapPoint", {
        snapPoints = nazgul.getTable("SNAP_POINTS"),
        localPos = localPos,
        maxDistance = NAZGUL_SNAP_DISTANCE,
    }) ~= nil
end

local function handleNazgulDrop(color, nazgul, worldPos, pickUpPos)
    if isSauronColor(color) then
        denyPowerUse(color, pickUpPos, "CANT_APPLY_POWER_ON_YOURSELF")
        return false
    end

    if not hasNazgulSnapPoint(nazgul, worldPos) then
        return false
    end

    Global.call("onPowerTokenPlacedNazgul", {amount = getTokenAmount(), guid = self.getGUID()})
    return true
end

local function handleDropTarget(color, target, worldPos, pickUpPos)
    local name = target.getName()

    if name == "Middle-Earth" then
        return handleMiddleEarthDrop(color, pickUpPos)
    end

    if target.memo == "Landmark" then
        return handleBlockedTargetDrop(color, target, pickUpPos, "LANDMARK_BLOCKED", colors.landmarks[name])
    end

    if target.memo == "Alliance" then
        return handleBlockedTargetDrop(color, target, pickUpPos, "ALLIANCE_BLOCKED", colors.cards["Green"])
    end

    if target.getGMNotes() == "Nazgul" then
        return handleNazgulDrop(color, target, worldPos, pickUpPos)
    end

    return true
end

function onDrop(color)
    if not isPowerTokenActive() then return end

    ensureLang()

    Wait.condition(function()
        if self.isDestroyed() then return end

        local pickUpPos = self.pick_up_position
        local worldPos = self.getPosition()
        local target = cast.getGround(self)

        if not target then return end

        if not handleDropTarget(color, target, worldPos, pickUpPos) then return end

        unlockCurrentTargetIfNeeded(target)
    end, function()
        return self.resting or self.isDestroyed()
    end)
end

function onPickUp(color)
    clearLockedTarget()

    if self.getGUID() ~= Global.call("getNazgulPowerTokenGUID") then return end

    Global.call("onPowerTokenRemovedNazgul", {amount = getTokenAmount(), guid = ""})
end

function returnPowerToken(pos)
    self.setPosition(pos)
    self.setRotation(RETURN_ROTATION)
end
