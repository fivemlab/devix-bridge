-- devix-bridge · progressbar (qb) (istemci)
-- ox_lib biçimindeki seçenekleri progressbar biçimine çevirir; sonuç gelene kadar bekler.
local pb = exports.progressbar
local n = 0

return {
    Progress = function(opts)
        n = n + 1
        local d, a = opts.disable or {}, opts.anim
        local p = promise.new()
        pb:Progress({
            name = 'devix_' .. n,
            duration = opts.duration,
            label = opts.label,
            useWhileDead = opts.useWhileDead or false,
            canCancel = opts.canCancel ~= false,
            controlDisables = {
                disableMovement = d.move or false, disableCarMovement = d.car or false,
                disableMouse = d.mouse or false, disableCombat = d.combat or false,
            },
            animation = a and { animDict = a.dict, anim = a.clip, flags = a.flag or 49 } or nil,
            prop = opts.prop and { model = opts.prop.model, bone = opts.prop.bone, coords = opts.prop.pos, rotation = opts.prop.rot } or nil,
        }, function(cancelled) p:resolve(not cancelled) end)
        return Citizen.Await(p)
    end,
}