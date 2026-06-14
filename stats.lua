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
