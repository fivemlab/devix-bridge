-- devix-bridge · karakterler · es_extended (istemci)
-- Config.Multichar açıkken ESX doğmayı yapmaz; karakter seçim scripti doğurur, sonra bu olaylar atılır.
local Bridge, U = ...

local M = {}

M.FrameworkSpawns = function() return false end
-- Seçim ekranını karakter seçim scripti oturum başlayınca kendisi açar
M.SelfStart = function() return true end

M.AfterSpawn = function(isNew)
    TriggerServerEvent('esx:onPlayerSpawn')
    TriggerEvent('esx:onPlayerSpawn')
    TriggerEvent('esx:restoreLoadout')
end

M.OnLogout = function(cb)
    return RegisterNetEvent('esx:onPlayerLogout', function() cb() end)
end


-- Bu framework oyuncuyu kendisi taşımaz (doğurma seçim ekranında); karartma zaten yok
M.QuietSpawn = function(on) end

return M
