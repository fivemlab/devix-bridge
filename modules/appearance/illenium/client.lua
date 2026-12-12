-- devix-bridge · görünüm · illenium-appearance (istemci)
local Bridge, U, resource = ...
local ia = exports[resource or 'illenium-appearance']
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
        if not app or not app.skin then baseModel(gender) return false end
        local skin = app.skin
        skin.model = skin.model or app.model
        ia:setPlayerAppearance(skin)
        return true
    end,

    -- Yeni karakter: cinsiyete göre model, illenium düzenleyicisi; kaydetme illenium'un kendi olayıyla
    OpenAppearanceCreator = function(gender, cb)
        baseModel(gender)
        ia:startPlayerCustomization(function(appearance)
            if appearance then TriggerServerEvent('illenium-appearance:server:saveAppearance', appearance) end
            cb(appearance ~= nil)
        end, { ped = false, headBlend = true, faceFeatures = true, headOverlays = true, components = true,
               props = true, allowExit = false, tattoos = true })
    end,
}