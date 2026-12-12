-- devix-bridge · MrNewbVehicleKeys (sunucu)
local Bridge, U = ...
local keys = exports.MrNewbVehicleKeys

return {
    GiveKeys = function(src, vehicle, plate)
        plate = U.plate(vehicle, plate)
        if not plate then return false end
        keys:GiveKeysByPlate(src, plate)
        return true
    end,
    RemoveKeys = function(src, vehicle, plate)
        plate = U.plate(vehicle, plate)
        if not plate then return false end
        keys:RemoveKeysByPlate(src, plate)
        return true
    end,
}