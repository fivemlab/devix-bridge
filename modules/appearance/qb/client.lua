-- devix-bridge · görünüm · qb-clothing (istemci)
local Bridge, U = ...
local MODELS = { [0] = joaat('mp_m_freemode_01'), [1] = joaat('mp_f_freemode_01') }

local function setModel(model)
    model = type(model) == 'string' and (tonumber(model) or joaat(model)) or model
    if not model or not IsModelInCdimage(model) then return false end
    if GetEntityModel(PlayerPedId()) == model then return true end
    RequestModel(model)
    local t = GetGameTimer() + 10000
    while not HasModelLoaded(model) and GetGameTimer() < t do Wait(0) end
    if not HasModelLoaded(model) then return false end
    SetPlayerModel(PlayerId(), model)
    SetModelAsNoLongerNeeded(model)
    return true
end

local function baseModel(gender)
    setModel(MODELS[gender == 1 and 1 or 0])
    SetPedDefaultComponentVariation(PlayerPedId())
end
return {
    ApplyAppearance = function(app, gender)
        if not app or not app.skin or not setModel(app.model) then baseModel(gender) return false end
        TriggerEvent('qb-clothing:client:loadPlayerClothing', app.skin, PlayerPedId())
        return true
    end,

    -- qb-clothing kapanınca haber vermez: menü açılıp NUI odağı bırakılınca bitti sayılır
    OpenAppearanceCreator = function(gender, cb)
        baseModel(gender)
        TriggerEvent('qb-clothes:client:CreateFirstCharacter')
        CreateThread(function()
            local t = GetGameTimer() + 3000
            while not IsNuiFocused() and GetGameTimer() < t do Wait(100) end
            while IsNuiFocused() do Wait(250) end
            cb(true)
        end)
    end,
}