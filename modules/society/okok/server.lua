-- devix-bridge · okokBanking meslek kasası (sunucu)
-- okokBanking'in AddMoney/RemoveMoney fonksiyonları sonuç döndürmez; bakiye burada kontrol edilir.
local bank = exports.okokBanking

local function balance(society)
    local v = bank:GetAccount(society)
    return type(v) == 'number' and v or 0
end

return {
    GetSocietyMoney = balance,
    AddSocietyMoney = function(society, amount)
        if type(amount) ~= 'number' or amount <= 0 then return false end
        bank:AddMoney(society, amount)
        return true
    end,
    RemoveSocietyMoney = function(society, amount)
        if type(amount) ~= 'number' or amount <= 0 or balance(society) < amount then return false end
        bank:RemoveMoney(society, amount)
        return true
    end,
}