-- devix-bridge · görünüm · illenium-appearance (sunucu)
-- qbx/qb/devix-core: playerskins tablosu; ESX: users.skin
-- Tüketici scriptin sunucu tarafında oxmysql yüklü olmalı.
local Bridge = ...

local function decode(v)
    if type(v) ~= 'string' or v == '' then return nil end
    local ok, r = pcall(json.decode, v)
    return ok and r or nil
end

return {
    GetAppearance = function(cid)
        if type(cid) ~= 'string' then return nil end
        if Bridge.framework == 'esx' then
            local skin = decode(MySQL.scalar.await('SELECT skin FROM users WHERE identifier = ?', { cid }))
            return skin and { model = skin.model, skin = skin } or nil
        end
        local row = MySQL.single.await('SELECT model, skin FROM playerskins WHERE citizenid = ? AND active = 1 LIMIT 1', { cid })
        local skin = row and decode(row.skin)
        return skin and { model = skin.model or row.model, skin = skin } or nil
    end,
}