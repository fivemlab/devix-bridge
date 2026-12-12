-- devix-bridge · görünüm · skinchanger + esx_skin (sunucu): users.skin
local Bridge = ...

return {
    GetAppearance = function(cid)
        if type(cid) ~= 'string' then return nil end
        local raw = MySQL.scalar.await('SELECT skin FROM users WHERE identifier = ?', { cid })
        if type(raw) ~= 'string' or raw == '' then return nil end
        local ok, skin = pcall(json.decode, raw)
        if not ok or type(skin) ~= 'table' then return nil end
        return { model = skin.sex == 1 and 'mp_f_freemode_01' or 'mp_m_freemode_01', skin = skin }
    end,
}