-- devix-bridge · karakterler · qbx_core (istemci)
-- qbx ve qb girişten sonra oyuncuyu taşımaz; doğmayı karakter seçim scripti yapar, sonra bu olaylar atılır.
local Bridge, U = ...

local M = {}

M.FrameworkSpawns = function() return false end
-- Seçim ekranını karakter seçim scripti oturum başlayınca kendisi açar
M.SelfStart = function() return true end

M.AfterSpawn = function(isNew)
    TriggerServerEvent('QBCore:Server:OnPlayerLoaded')
    TriggerEvent('QBCore:Client:OnPlayerLoaded')
    TriggerEvent('qb-weathersync:client:EnableSync')
end

M.OnLogout = function(cb)
    return RegisterNetEvent('qbx_core:client:playerLoggedOut', function() cb() end)
end


-- Bu framework oyuncuyu kendisi taşımaz (doğurma seçim ekranında); karartma zaten yok
M.QuietSpawn = function(on) end

return M
