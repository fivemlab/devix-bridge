-- devix-bridge · qb-banking meslek kasası (sunucu, 2023 sonrası qb-banking)
local bank = exports['qb-banking']

local function balance(society)
    local v = bank:GetAccountBalance(society)
    return type(v) == 'number' and v or 0
end

return {
    GetSocietyMoney = balance,
    AddSocietyMoney = function(society, amount, reason)
        if type(amount) ~= 'number' or amount <= 0 then return false end
        return bank:AddMoney(society, amount, reason or 'devix') == true
    end,
    RemoveSocietyMoney = function(society, amount, reason)
        if type(amount) ~= 'number' or amount <= 0 or balance(society) < amount then return false end
        return bank:RemoveMoney(society, amount, reason or 'devix') == true
    end,
}