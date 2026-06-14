local cast = {}

function cast.getGroundByTag(obj, tag)
    if obj == nil then return end
    local hits = cast.rayDown(obj)
    for _, hit in ipairs(hits) do
        if hit.hit_object.hasTag(tag) then
            return hit.hit_object
        end
    end
    return nil
end

function cast.getGround(obj)
    if obj == nil then return end
    local hits = cast.rayDown(obj)
    for _, hit in ipairs(hits) do
        return hit.hit_object
    end
end

function cast.rayDown(obj)
    if obj == nil then return end
    local oPos = obj.getPosition()
    local oBounds = obj.getBoundsNormalized()
    local hits = Physics.cast({
        origin = {oPos[1], oPos[2] - math.floor(oBounds.size.y / 2 * 10) / 10, oPos[3]},
        direction = {0, -0.1, 0},
        max_distance = 0.1,
        type = 1,
        debug = Global.getVar("devMode")
    })
    return hits
end

function cast.inside(zone)
    if zone == nil then return end
    local pos = zone.getPosition()
    local bounds = zone.getBoundsNormalized()
    local hits = Physics.cast({
        origin = {pos[1], pos[2] + bounds.size.y / 2, pos[3]},
        direction = {0, -1, 0},
        max_distance = bounds.size.y,
        type = 1,
        debug = Global.getVar("devMode")
    })
    local hitObjects = {}
    for _, v in ipairs(hits) do
        if v.hit_object.hasMatchingTag(zone) then
            table.insert(hitObjects, v.hit_object)
        end
    end
    return hitObjects
end

function cast.up(obj, distance, offset, multiplier)
    if obj == nil then return end
    local dist = distance or 1
    local offset = offset or 0
    local multi = multiplier or 1
    local oPos = obj.getPosition()
    local oBounds = obj.getBoundsNormalized()
    local size = {oBounds.size.x * multi, dist, oBounds.size.z * multi}
    local hits = Physics.cast({
        origin = {oPos[1], oPos[2] + dist / 2 + oBounds.size.y / 2 + offset, oPos[3]},
        direction = {0, 1, 0},
        type = 3,
        size = size,
        max_distance = 0,
        debug = Global.getVar("devMode")
    })
    local hitObjects = {}
    for _, v in ipairs(hits) do
        if v.hit_object ~= obj then
            table.insert(hitObjects, v.hit_object)
        end
    end
    return hitObjects
end

function cast.down(obj, distance, offset, multiplier)
    if obj == nil then return end
    local dist = distance or 1
    local offset = offset or 0
    local multi = multiplier or 1
    local oPos = obj.getPosition()
    local oBounds = obj.getBoundsNormalized()
    local size = {oBounds.size.x * multi, dist, oBounds.size.z * multi}
    local hits = Physics.cast({
        origin = {oPos[1], oPos[2] - dist / 2 - oBounds.size.y / 2 - offset, oPos[3]},
        direction = {0, -1, 0},
        type = 3,
        size = size,
        max_distance = 0,
        debug = Global.getVar("devMode")
    })
    local hitObjects = {}
    for _, v in ipairs(hits) do
        if v.hit_object ~= obj then
            table.insert(hitObjects, v.hit_object)
        end
    end
    return hitObjects
end

return cast