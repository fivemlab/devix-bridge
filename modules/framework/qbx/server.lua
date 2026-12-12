-- devix-bridge · qbx_core (sunucu)
-- qbx_core'un sayı/boolean döndüren export'ları kullanılır. Oyuncu nesnesi hiçbir zaman sınırdan geçirilmez.
local Bridge, U = ...
local qbx = exports.qbx_core

local ACCOUNT = { cash = 'cash', bank = 'bank', crypto = 'crypto' }

local M = {}

function M.GetMoney(src, account)
    local t = ACCOUNT[account]
    if not t then return 0 end
    local v = qbx:GetMoney(src, t)
    return type(v) == 'number' and v or 0
end

function M.AddMoney(src, account, amount, reason)
    local t = ACCOUNT[account]
    if not t or type(amount) ~= 'number' or amount <= 0 then return false end
    return qbx:AddMoney(src, t, amount, reason) == true
end

function M.RemoveMoney(src, account, amount, reason)
    local t = ACCOUNT[account]
    if not t or type(amount) ~= 'number' or amount <= 0 then return false end
    return qbx:RemoveMoney(src, t, amount, reason) == true
end

function M.SetMoney(src, account, amount, reason)
    local t = ACCOUNT[account]
    if not t or type(amount) ~= 'number' or amount < 0 then return false end
    return qbx:SetMoney(src, t, amount, reason) == true
end

function M.SetJob(src, job, grade)
    return qbx:SetJob(src, job, grade or 0) == true
end

function M.GetMetadata(src, key)
    return qbx:GetMetadata(src, key)
end

function M.SetMetadata(src, key, value)
    qbx:SetMetadata(src, key, value)
    return true
end

-- cb(source, item)
function M.RegisterUsableItem(name, cb)
    qbx:CreateUseableItem(name, cb)
end

return M
