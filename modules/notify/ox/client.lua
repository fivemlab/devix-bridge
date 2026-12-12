-- devix-bridge · ox_lib bildirimi (istemci)
local TYPE = { info = 'inform', inform = 'inform', success = 'success', error = 'error', warning = 'warning' }

return {
    Notify = function(message, nType, duration, title)
        TriggerEvent('ox_lib:notify', {
            title = title, description = message, type = TYPE[nType] or 'inform', duration = duration,
        })
    end,
}