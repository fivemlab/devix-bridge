-- devix-bridge · qb-target (istemci)
-- ox_target biçimindeki seçenekleri qb-target biçimine çevirir.
local qb = exports['qb-target']
local zoneN = 0

local function convert(options)
    local out, dist = {}, 0
    for i = 1, #options do
        local o = options[i]
        dist = math.max(dist, o.distance or 2.0)
        out[i] = {
            label = o.label,
            icon = o.icon,
            job = o.groups,
            item = o.items,
            canInteract = o.canInteract and function(entity, distance) return o.canInteract(entity, distance, GetEntityCoords(entity), o.name) end or nil,
            action = function(entity)
                if o.onSelect then o.onSelect({ entity = entity, name = o.name }) end
            end,
        }
    end
    return { options = out, distance = dist > 0 and dist or 2.0 }
end

local function labels(options, names)
    if not names then return nil end
    local want, out = {}, {}
    for i = 1, #names do want[names[i]] = true end
    for i = 1, #(options or {}) do if want[options[i].name] then out[#out + 1] = options[i].label end end
    return out
end

local entityOpts, modelOpts = {}, {}

return {
    AddBoxZone = function(zone)
        zoneN = zoneN + 1
        local id = zone.name or ('devix_zone_' .. zoneN)
        local c, s = zone.coords, zone.size
        qb:AddBoxZone(id, vector3(c.x, c.y, c.z), s.y, s.x, {
            name = id, heading = zone.rotation or 0, debugPoly = zone.debug or false,
            minZ = c.z - s.z / 2, maxZ = c.z + s.z / 2,
        }, convert(zone.options))
        return id
    end,
    RemoveZone = function(id) qb:RemoveZone(id) end,
    AddLocalEntity = function(entity, options)
        entityOpts[entity] = options
        qb:AddTargetEntity(entity, convert(options))
    end,
    RemoveLocalEntity = function(entity, names)
        qb:RemoveTargetEntity(entity, labels(entityOpts[entity], names))
        if not names then entityOpts[entity] = nil end
    end,
    AddModel = function(models, options)
        modelOpts[models] = options
        qb:AddTargetModel(models, convert(options))
    end,
    RemoveModel = function(models, names)
        qb:RemoveTargetModel(models, labels(modelOpts[models], names))
    end,
}