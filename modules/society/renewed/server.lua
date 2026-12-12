-- devix-bridge · Renewed-Banking meslek kasası (sunucu)
-- Hesap adı = meslek adı (ör. 'police'). removeAccountMoney bakiyeyi kendisi kontrol eder.
local bank = exports['Renewed-Banking']

return {
    GetSocietyMoney = function(society)
        local v = bank:getAccountMoney(society)
        return type(v) == 'number' and v or 0
    end,
    AddSocietyMoney = function(society, amount)
        if type(amount) ~= 'number' or amount <= 0 then return false end
        return bank:addAccountMoney(society, amount) == true
    end,
    RemoveSocietyMoney = function(society, amount)
        if type(amount) ~= 'number' or amount <= 0 then return false end
        return bank:removeAccountMoney(society, amount) == true
    end,
}