-- devix-bridge · qs-vehiclekeys (sunucu)
local Bridge, U = ...
local keys = exports['qs-vehiclekeys']

local function model(vehicle)
    return vehicle and vehicle ~= 0 and DoesEntityExist(vehicle) and GetEntityModel(vehicle) or nil
end

return {
    GiveKeys = function(src, vehicle, plate)
        plate = U.plate(vehicle, plate)
        if not plate then return false end
        keys:GiveServerKeys(src, plate, model(vehicle), true)
        return true
    end,
    RemoveKeys = function(src, vehicle, plate)
        plate = U.plate(vehicle, plate)
        if not plate then return false end
        keys:RemoveServerKeys(src, plate, model(vehicle))
        return true
    end,
}