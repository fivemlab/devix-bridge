-- devix-bridge · görünüm · yok (istemci)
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
    -- app: GetAppearance sonucu (burada hep nil); gender: 0 erkek, 1 kadın
    ApplyAppearance = function(app, gender) baseModel(gender) return true end,
    OpenAppearanceCreator = function(gender, cb) baseModel(gender) cb(true) end,
}
