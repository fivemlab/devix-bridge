-- devix-bridge · devix-core bildirimi (istemci, ox_lib yoksa)
return {
    Notify = function(msg) TriggerEvent('devix-core:client:notify', msg) end,
}