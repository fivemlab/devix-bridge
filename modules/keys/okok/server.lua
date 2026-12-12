-- devix-bridge · okokGarage anahtarları (sunucu)
local Bridge, U = ...

return {
    GiveKeys = function(src, vehicle, plate)
        plate = U.plate(vehicle, plate)
        if not plate then return false end
        TriggerClientEvent('okokGarage:GiveKeys', src, plate)
        return true
    end,
    RemoveKeys = function(src, vehicle, plate)
        plate = U.plate(vehicle, plate)
        if not plate then return false end
        TriggerClientEvent('okokGarage:RemoveKeys', src, plate)
        return true
    end,
}