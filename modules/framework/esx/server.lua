-- devix-bridge · es_extended (sunucu)
-- xPlayer kaynak (src) başına bir kez alınır ve önbelleğe konur; giriş/çıkışta temizlenir.
-- Not: ESX'in removeAccountMoney fonksiyonu bakiyeyi kontrol etmez, bu yüzden kontrol burada yapılır.
local Bridge, U = ...
local ESX = exports.es_extended:getSharedObject()

local ACCOUNT = { cash = 'money', bank = 'bank', black = 'black_money' }
local cache = {}

local function getPlayer(src)
    local p = cache[src]
    if p == nil then
        p = ESX.GetPlayerFromId(src) or false
        if p then cache[src] = p end
    end
    return p or nil
end

local function drop(src) cache[src] = nil end

local handlers = {
    AddEventHandler('esx:playerLoaded', drop),
    AddEventHandler('esx:playerLogout', drop),
    AddEventHandler('esx:playerDropped', drop),
}

local M = { _getPlayer = getPlayer, _esx = ESX }

function M._unload()
    for i = 1, #handlers do RemoveEventHandler(handlers[i]) end
    cache = {}
end

local function balance(p, t)
    local acc = p.getAccount(t)
    return acc and acc.money or nil
end

function M.GetMoney(src, account)
    local p, t = getPlayer(src), ACCOUNT[account]
    if not p or not t then return 0 end
    return balance(p, t) or 0
end

function M.AddMoney(src, account, amount, reason)
    local p, t = getPlayer(src), ACCOUNT[account]
    if not p or not t or type(amount) ~= 'number' or amount <= 0 then return false end
    if balance(p, t) == nil then return false end
    return (pcall(p.addAccountMoney, t, amount, reason))
end

function M.RemoveMoney(src, account, amount, reason)
    local p, t = getPlayer(src), ACCOUNT[account]
    if not p or not t or type(amount) ~= 'number' or amount <= 0 then return false end
    local have = balance(p, t)
    if not have or have < amount then return false end
    return (pcall(p.removeAccountMoney, t, amount, reason))
end

function M.SetMoney(src, account, amount, reason)
    local p, t = getPlayer(src), ACCOUNT[account]
    if not p or not t or type(amount) ~= 'number' or amount < 0 then return false end
    if balance(p, t) == nil then return false end
    return (pcall(p.setAccountMoney, t, amount, reason))
end

function M.SetJob(src, job, grade)
    local p = getPlayer(src)
    if not p or not ESX.DoesJobExist(job, grade or 0) then return false end
    p.setJob(job, grade or 0)
    return true
end

function M.GetMetadata(src, key)
    local p = getPlayer(src)
    if not p then return nil end
    return p.getMeta(key)
end

function M.SetMetadata(src, key, value)
    local p = getPlayer(src)
    if not p then return false end
    p.setMeta(key, value)
    return true
end

-- cb(source, item)
function M.RegisterUsableItem(name, cb)
    ESX.RegisterUsableItem(name, function(source, itemName, item)
        cb(source, item or { name = itemName })
    end)
end

return M
