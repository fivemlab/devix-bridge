-- devix-bridge · ESX bildirimi (istemci)
return {
    Notify = function(message, nType, duration, title)
        TriggerEvent('esx:showNotification', message, nType or 'info', duration, title)
    end,
}