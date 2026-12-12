-- devix-bridge · ox_target (istemci)
-- Seçenek biçimi ox_target ile aynıdır: { name, label, icon, distance, groups, items, canInteract(entity, distance, coords, name), onSelect(data) }
local ox = exports.ox_target

return {
    -- zone = { coords = vec3, size = vec3, rotation = 0, debug = false, options = {...} } → id
    AddBoxZone = function(zone)
        return ox:addBoxZone({ coords = zone.coords, size = zone.size, rotation = zone.rotation or 0, debug = zone.debug, options = zone.options })
    end,
    RemoveZone = function(id) ox:removeZone(id) end,
    AddLocalEntity = function(entity, options) ox:addLocalEntity(entity, options) end,
    RemoveLocalEntity = function(entity, names) ox:removeLocalEntity(entity, names) end,
    AddModel = function(models, options) ox:addModel(models, options) end,
    RemoveModel = function(models, names) ox:removeModel(models, names) end,
}