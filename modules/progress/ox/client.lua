-- devix-bridge · ox_lib ilerleme çubuğu (istemci)
-- opts: ox_lib progressBar biçimi { duration, label, canCancel, disable = {move, car, combat, mouse}, anim = {dict, clip, flag}, prop }
-- Dönüş: tamamlandıysa true, iptal edildiyse false.
local ox = exports.ox_lib

return {
    Progress = function(opts)
        return ox:progressBar(opts) == true
    end,
}