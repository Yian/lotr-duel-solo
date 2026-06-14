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