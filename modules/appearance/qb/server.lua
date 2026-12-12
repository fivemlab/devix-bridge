-- devix-bridge · görünüm · qb-clothing (sunucu): playerskins tablosu
local Bridge = ...

return {
    GetAppearance = function(cid)
        if type(cid) ~= 'string' then return nil end
        local row = MySQL.single.await('SELECT model, skin FROM playerskins WHERE citizenid = ? AND active = 1 LIMIT 1', { cid })
        if not row or not row.skin then return nil end
        local ok, skin = pcall(json.decode, row.skin)
        return ok and skin and { model = row.model, skin = skin } or nil
    end,
}