-- devix-bridge · qb-core bildirimi (istemci)
local TYPE = { info = 'primary', inform = 'primary', success = 'success', error = 'error', warning = 'error' }

return {
    Notify = function(message, nType, duration)
        TriggerEvent('QBCore:Notify', message, TYPE[nType] or 'primary', duration)
    end,
}