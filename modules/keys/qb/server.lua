-- devix-bridge · qb-vehiclekeys (sunucu)
local Bridge, U = ...

return {
    GiveKeys = function(src, vehicle, plate)
        plate = U.plate(vehicle, plate)
        if not plate then return false end
        TriggerClientEvent('vehiclekeys:client:SetOwner', src, plate)
        return true
    end,
    RemoveKeys = function(src, vehicle, plate)
        plate = U.plate(vehicle, plate)
        if not plate then return false end
        TriggerClientEvent('qb-vehiclekeys:client:RemoveKeys', src, plate)
        return true
    end,
}