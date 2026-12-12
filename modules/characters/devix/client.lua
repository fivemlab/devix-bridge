-- devix-bridge · karakterler · devix-core (istemci)
-- devix-core doğmayı kendisi yapar (Core.Load → devix-core:client:loaded), burada ek olay yok.
local Bridge, U = ...

local M = {}

M.FrameworkSpawns = function() return true end
M.AfterSpawn = function(isNew) end

-- Bir sonraki doğurmada ekranı karartma (seçim ekranı kendi kamera geçişini yapar)
M.QuietSpawn = function(on) exports['devix-core']:SetQuietSpawn(on) end

-- devix-core seçim ekranını kendisi ister (girişte ve çıkışta): devix-core:client:showCharacters
M.SelfStart = function() return false end

-- Seçim ekranı yeniden açılmalı (çıkış / karakter değiştirme) olunca cb çağrılır
M.OnLogout = function(cb)
    return AddEventHandler('devix-core:client:showCharacters', function() cb() end)
end

return M
