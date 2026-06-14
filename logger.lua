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