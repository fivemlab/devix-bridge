-- devix-bridge · wasabi_carlock (sunucu)
local Bridge, U = ...
local keys = exports.wasabi_carlock

return {
    GiveKeys = function(src, vehicle, plate)
        plate = U.plate(vehicle, plate)
        if not plate then return false end
        keys:GiveKey(src, plate)
        return true
    end,
    RemoveKeys = function(src, vehicle, plate)
        plate = U.plate(vehicle, plate)
        if not plate then return false end
        keys:RemoveKey(src, plate)
        return true
    end,
}