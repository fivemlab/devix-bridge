-- devix-bridge · qb-core bildirimi (sunucu)
local TYPE = { info = 'primary', inform = 'primary', success = 'success', error = 'error', warning = 'error' }

return {
    Notify = function(src, message, nType, duration)
        TriggerClientEvent('QBCore:Notify', src, message, TYPE[nType] or 'primary', duration)
    end,
}