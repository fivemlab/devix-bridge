-- devix-bridge · görünüm · devix-appearance (istemci)
local Bridge, U, resource = ...
local RES = resource or 'devix-appearance'
local app = exports[RES]
local MODELS = { [0] = `mp_m_freemode_01`, [1] = `mp_f_freemode_01` }

-- Düzenleyici kapandıktan sonraki ilk "görünüm yok" çağrısı, yeni yapılan görünümü silmesin
local keepCurrent = false

local function baseModel(gender)
    local model = MODELS[gender == 1 and 1 or 0]
    if GetEntityModel(PlayerPedId()) ~= model then
        RequestModel(model)
        local t = GetGameTimer() + 10000
        while not HasModelLoaded(model) and GetGameTimer() < t do Wait(0) end
        if not HasModelLoaded(model) then return end
        SetPlayerModel(PlayerId(), model)
        SetModelAsNoLongerNeeded(model)
    end
    SetPedDefaultComponentVariation(PlayerPedId())
end

return {
    -- data: GetAppearance sonucu { model, skin } (nil olabilir), gender: 0 erkek, 1 kadın
    ApplyAppearance = function(data, gender)
        if not data or type(data.skin) ~= 'table' then
            if keepCurrent then keepCurrent = false return true end
            baseModel(gender)
            return false
        end
        keepCurrent = false
        local skin = data.skin
        skin.model = skin.model or data.model
        local ok, normalized = pcall(function() return app:NormalizeSkinForAppearance(skin) end)
        if ok and type(normalized) == 'table' and next(normalized) then skin = normalized end
        local applied = false
        pcall(function() applied = app:ApplyPlayerSkin(skin, { applyClotheItem = false }) == true end)
        if not applied then baseModel(gender) end
        return applied
    end,

    -- Yeni karakter: cinsiyete göre model, devix-appearance düzenleyicisi; kaydı devix-appearance yapar
    OpenAppearanceCreator = function(gender, cb)
        app:OpenNewCharacterAppearance(gender == 1 and 1 or 0, function(saved)
            keepCurrent = true
            cb(saved == true)
        end)
    end,
}
