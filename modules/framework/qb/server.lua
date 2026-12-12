-- devix-bridge · qb-core (sunucu)
-- qb-core'un sayı döndüren export'u yok; işlemler oyuncu nesnesinin Functions'ı üzerinden yapılır.
-- Oyuncu nesnesi kaynak (src) başına bir kez alınır ve önbelleğe konur: sonraki çağrılarda nesne
-- tekrar kopyalanmaz, sadece küçük argümanlarla tek bir fonksiyon referansı çağrılır.
-- Önbellek giriş/çıkış olaylarında temizlenir. PlayerData önbellekten OKUNMAZ (bayat olabilir).
local Bridge, U = ...
local QBCore = exports['qb-core']:GetCoreObject()

local ACCOUNT = { cash = 'cash', bank = 'bank', crypto = 'crypto' }
local cache = {}

local function getPlayer(src)
    local p = cache[src]
    if p == nil then
        p = QBCore.Functions.GetPlayer(src) or false
        if p then cache[src] = p end
    end
    return p or nil
end

local function drop(src) cache[src] = nil end
local function dropLoaded(player) if player and player.PlayerData then cache[player.PlayerData.source] = nil end end

local handlers = {
    AddEventHandler('QBCore:Server:PlayerLoaded', dropLoaded),
    AddEventHandler('QBCore:Server:OnPlayerUnload', drop),
    AddEventHandler('playerDropped', function() cache[source] = nil end),
}

local M = { _getPlayer = getPlayer }

function M._unload()
    for i = 1, #handlers do RemoveEventHandler(handlers[i]) end
    cache = {}
end

function M.GetMoney(src, account)
    local p, t = getPlayer(src), ACCOUNT[account]
    if not p or not t then return 0 end
    return p.Functions.GetMoney(t) or 0
end

function M.AddMoney(src, account, amount, reason)
    local p, t = getPlayer(src), ACCOUNT[account]
    if not p or not t or type(amount) ~= 'number' or amount <= 0 then return false end
    return p.Functions.AddMoney(t, amount, reason) == true
end

function M.RemoveMoney(src, account, amount, reason)
    local p, t = getPlayer(src), ACCOUNT[account]
    if not p or not t or type(amount) ~= 'number' or amount <= 0 then return false end
    -- qb-core bakiyeyi kendisi kontrol eder ve yetmezse false döner
    return p.Functions.RemoveMoney(t, amount, reason) == true
end

function M.SetMoney(src, account, amount, reason)
    local p, t = getPlayer(src), ACCOUNT[account]
    if not p or not t or type(amount) ~= 'number' or amount < 0 then return false end
    return p.Functions.SetMoney(t, amount, reason) == true
end

function M.SetJob(src, job, grade)
    local p = getPlayer(src)
    if not p then return false end
    return p.Functions.SetJob(job, grade or 0) == true
end

function M.GetMetadata(src, key)
    local p = getPlayer(src)
    if not p then return nil end
    return p.Functions.GetMetaData(key)
end

function M.SetMetadata(src, key, value)
    local p = getPlayer(src)
    if not p then return false end
    p.Functions.SetMetaData(key, value)
    return true
end

-- cb(source, item)
function M.RegisterUsableItem(name, cb)
    QBCore.Functions.CreateUseableItem(name, cb)
end

return M
