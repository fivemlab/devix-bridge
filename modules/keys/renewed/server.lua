-- devix-bridge · Renewed-Vehiclekeys (sunucu)
local Bridge, U = ...
local keys = exports['Renewed-Vehiclekeys']

return {
    GiveKeys = function(src, vehicle, plate)
        plate = U.plate(vehicle, plate)
        if not plate then return false end
        keys:addKey(src, plate)
        return true
    end,
    RemoveKeys = function(src, vehicle, plate)
        plate = U.plate(vehicle, plate)
        if not plate then return false end
        keys:removeKey(src, plate)
        return true
    end,
}