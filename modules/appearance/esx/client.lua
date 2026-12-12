-- devix-bridge · görünüm · skinchanger + esx_skin (istemci)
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
        if not app or not app.skin then baseModel(gender) return false end
        setModel(app.model)
        TriggerEvent('skinchanger:loadSkin', app.skin)
        return true
    end,

    OpenAppearanceCreator = function(gender, cb)
        baseModel(gender)
        TriggerEvent('skinchanger:loadSkin', { sex = gender == 1 and 1 or 0 }, function()
            TriggerEvent('esx_skin:openSaveableMenu', function() cb(true) end, function() cb(false) end)
        end)
    end,
}