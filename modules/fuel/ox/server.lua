-- devix-bridge · ox_fuel (sunucu)
-- ox_fuel yakıtı araç statebag'inde tutar; sunucudan yazılan değer istemcide otomatik uygulanır.
local function clamp(v) v = tonumber(v) or 0 return v < 0 and 0 or v > 100 and 100 or v end

return {
    SetFuel = function(vehicle, amount)
        if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return false end
        Entity(vehicle).state:set('fuel', clamp(amount), true)
        return true
    end,
    GetFuel = function(vehicle)
        if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return nil end
        return Entity(vehicle).state.fuel
    end,
}