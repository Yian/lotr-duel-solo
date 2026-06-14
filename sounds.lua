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