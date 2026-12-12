-- devix-bridge · ox_lib metin kutusu (istemci)
local ox = exports.ox_lib

return {
    ShowTextUI = function(text, opts) ox:showTextUI(text, opts) end,
    HideTextUI = function() ox:hideTextUI() end,
}