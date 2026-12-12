-- devix-bridge · yakıt scripti yok (istemci): oyunun kendi yakıt değeri kullanılır
local EVENT = ('devix-bridge:%s:fuel'):format(GetCurrentResourceName())
local function clamp(v) v = tonumber(v) or 0 return v < 0 and 0 or v > 100 and 100 or v end

local M = {}

M.SetFuel = function(vehicle, amount)
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return false end
    amount = clamp(amount)
    SetVehicleFuelLevel(vehicle, amount + 0.0)
    return true
end

M.GetFuel = function(vehicle)
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return nil end
    return GetVehicleFuelLevel(vehicle)
end

-- Sunucudan gelen yakıt ayarı (sadece bu scriptin sunucu tarafından)
RegisterNetEvent(EVENT)
local handler = AddEventHandler(EVENT, function(netId, amount)
    if not NetworkDoesNetworkIdExist(netId) then return end
    M.SetFuel(NetToVeh(netId), amount)
end)

function M._unload() RemoveEventHandler(handler) end

return M