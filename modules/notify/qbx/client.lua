-- devix-bridge · qbx_core bildirimi (istemci)
local qbx = exports.qbx_core
local TYPE = { info = 'inform', inform = 'inform', success = 'success', error = 'error', warning = 'warning' }

return {
    Notify = function(message, nType, duration, title)
        qbx:Notify(title and { text = title, caption = message } or message, TYPE[nType] or 'inform', duration)
    end,
}