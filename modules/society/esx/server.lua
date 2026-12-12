-- devix-bridge · esx_addonaccount meslek kasası (sunucu)
-- Hesap adı 'society_<meslek>'. Olay geri çağrısı aynı karede çalışır (esx_addonaccount bekletmez).
local function account(society)
    local acc
    TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. society, function(a) acc = a end)
    return acc
end

return {
    GetSocietyMoney = function(society)
        local acc = account(society)
        return acc and acc.money or 0
    end,
    AddSocietyMoney = function(society, amount)
        if type(amount) ~= 'number' or amount <= 0 then return false end
        local acc = account(society)
        if not acc then return false end
        acc.addMoney(amount)
        return true
    end,
    RemoveSocietyMoney = function(society, amount)
        if type(amount) ~= 'number' or amount <= 0 then return false end
        local acc = account(society)
        if not acc or (acc.money or 0) < amount then return false end
        acc.removeMoney(amount)
        return true
    end,
}