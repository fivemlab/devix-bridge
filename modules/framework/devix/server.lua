-- devix-bridge · devix-core (sunucu)
-- devix-core'un export'ları zaten sayı / boolean döndürür; burada sadece hesap adı eşlenir.
local core = exports['devix-core']

local ACCOUNT = { cash = 'cash', money = 'cash', bank = 'bank' }

local function acct(a) return ACCOUNT[a] or a end

return {
    GetMoney = function(src, account) return core:GetMoney(src, acct(account)) or 0 end,
    AddMoney = function(src, account, amount, reason) return core:AddMoney(src, acct(account), amount, reason) == true end,
    RemoveMoney = function(src, account, amount, reason) return core:RemoveMoney(src, acct(account), amount, reason) == true end,
    SetMoney = function(src, account, amount, reason) return core:SetMoney(src, acct(account), amount, reason) == true end,
    SetJob = function(src, job, grade) return core:SetJob(src, job, grade or 0) == true end,
    GetMetadata = function(src, key) return core:GetMetadata(src, key) end,
    SetMetadata = function(src, key, value) return core:SetMetadata(src, key, value) == true end,
    RegisterUsableItem = function(item, fn) return core:CreateUseableItem(item, fn) end,
}