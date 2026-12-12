-- devix-bridge · ESX bildirimi (sunucu)
return {
    Notify = function(src, message, nType, duration, title)
        TriggerClientEvent('esx:showNotification', src, message, nType or 'info', duration, title)
    end,
}