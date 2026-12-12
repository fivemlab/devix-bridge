-- devix-bridge · export tabanlı yakıt scriptleri (istemci): LegacyFuel, cdn-fuel, ps-fuel, lc_fuel, Renewed-Fuel, okokGasStation, rcore_fuel
-- Hepsi SetFuel(vehicle, amount) / GetFuel(vehicle) export'unu verir.
local Bridge, U, resource = ...
local fuel = exports[resource]
local EVENT = ('devix-bridge:%s:fuel'):format(GetCurrentResourceName())
local function clamp(v) v = tonumber(v) or 0 return v < 0 and 0 or v > 100 and 100 or v end

local M = {}

M.SetFuel = function(vehicle, amount)
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return false end
    amount = clamp(amount)
    fuel:SetFuel(vehicle, amount + 0.0)
    return true
end

M.GetFuel = function(vehicle)
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return nil end
    return fuel:GetFuel(vehicle)
end

-- Sunucudan gelen yakıt ayarı (sadece bu scriptin sunucu tarafından)
RegisterNetEvent(EVENT)
local handler = AddEventHandler(EVENT, function(netId, amount)
    if not NetworkDoesNetworkIdExist(netId) then return end
    M.SetFuel(NetToVeh(netId), amount)
end)

function M._unload() RemoveEventHandler(handler) end

return M