-- devix-bridge · ox_lib bildirimi (sunucu)
-- type: success | error | info | warning
local TYPE = { info = 'inform', inform = 'inform', success = 'success', error = 'error', warning = 'warning' }

return {
    Notify = function(src, message, nType, duration, title)
        TriggerClientEvent('ox_lib:notify', src, {
            title = title, description = message, type = TYPE[nType] or 'inform', duration = duration,
        })
    end,
}