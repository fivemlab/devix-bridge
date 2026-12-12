-- devix-bridge · qbx_vehiclekeys (sunucu) · araç varlığı gerekir
local Bridge, U = ...
local keys = exports.qbx_vehiclekeys

return {
    GiveKeys = function(src, vehicle)
        if not vehicle or vehicle == 0 then return false end
        keys:GiveKeys(src, vehicle, true)
        return true
    end,
    RemoveKeys = function(src, vehicle)
        if not vehicle or vehicle == 0 then return false end
        keys:RemoveKeys(src, vehicle, true)
        return true
    end,
}