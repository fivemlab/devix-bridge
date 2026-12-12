-- devix-bridge · esx_textui (istemci)
local function ui() return GetResourceState('esx_textui') == 'started' and exports.esx_textui or nil end

return {
    ShowTextUI = function(text, opts) local t = ui() if t then t:TextUI(text, opts and opts.type or 'info') end end,
    HideTextUI = function() local t = ui() if t then t:HideUI() end end,
}