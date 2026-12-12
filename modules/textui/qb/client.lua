-- devix-bridge · qb-core DrawText (istemci)
local core = exports['qb-core']

return {
    ShowTextUI = function(text, opts) core:DrawText(text, opts and opts.position or 'left') end,
    HideTextUI = function() core:HideText() end,
}