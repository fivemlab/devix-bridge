-- devix-bridge · cd_garage anahtarları (sunucu)
local Bridge, U = ...

return {
    GiveKeys = function(src, vehicle, plate)
        plate = U.plate(vehicle, plate)
        if not plate then return false end
        TriggerClientEvent('cd_garage:AddKeys', src, plate)
        return true
    end,
    RemoveKeys = function(src, vehicle, plate)
        plate = U.plate(vehicle, plate)
        if not plate then return false end
        TriggerClientEvent('cd_garage:RemoveKeys', src, plate)
        return true
    end,
}