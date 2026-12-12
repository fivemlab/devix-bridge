-- devix-bridge · export tabanlı yakıt scriptleri (sunucu)
-- Sunucu, export'la çalışan yakıt scriptlerine doğrudan erişemez; değeri aracın sahibi olan istemciye,
-- BU scriptin kendi istemci tarafına gönderir (olay adı scripte özeldir, başka scriptler tetiklenmez).
local EVENT = ('devix-bridge:%s:fuel'):format(GetCurrentResourceName())

local function clamp(v) v = tonumber(v) or 0 return v < 0 and 0 or v > 100 and 100 or v end

return {
    SetFuel = function(vehicle, amount)
        if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return false end
        amount = clamp(amount)
        Entity(vehicle).state:set('fuel', amount, true)
        local owner = NetworkGetEntityOwner(vehicle)
        if owner and owner > 0 then
            TriggerClientEvent(EVENT, owner, NetworkGetNetworkIdFromEntity(vehicle), amount)
        end
        return true
    end,
    GetFuel = function(vehicle)
        if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return nil end
        return Entity(vehicle).state.fuel
    end,
}