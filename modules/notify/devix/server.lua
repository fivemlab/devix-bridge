-- devix-bridge · devix-core bildirimi (sunucu, ox_lib yoksa)
return {
    Notify = function(src, msg) TriggerClientEvent('devix-core:client:notify', src, msg) end,
}