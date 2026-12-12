-- devix-bridge · ox_fuel (istemci)
local function clamp(v) v = tonumber(v) or 0 return v < 0 and 0 or v > 100 and 100 or v end

return {
    SetFuel = function(vehicle, amount)
        if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return false end
        amount = clamp(amount)
        Entity(vehicle).state:set('fuel', amount, true)
        SetVehicleFuelLevel(vehicle, amount + 0.0)
        return true
    end,
    GetFuel = function(vehicle)
        if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return nil end
        return Entity(vehicle).state.fuel or GetVehicleFuelLevel(vehicle)
    end,
}