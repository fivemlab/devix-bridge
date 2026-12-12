-- devix-bridge · devix-inventory (sunucu)
local Bridge, U = ...
local inv = exports['devix-inventory']
local labels = {}

local M = {}

-- devix-inventory'de metadata alanının adı info'dur
function M.AddItem(src, item, count, metadata)
    return inv:AddItem(src, item, count or 1, nil, metadata) == true
end

function M.RemoveItem(src, item, count, _, slot)
    return inv:RemoveItem(src, item, count or 1, slot) == true
end

function M.GetItemCount(src, item)
    return tonumber(inv:GetItemCount(src, item)) or 0
end

function M.CanCarryItem(src, item, count)
    return inv:CanCarryItem(src, item, count or 1) == true
end

function M.GetItemLabel(item)
    local l = labels[item]
    if l == nil then
        local data = inv:Items(item)
        l = data and data.label or item
        labels[item] = l
    end
    return l
end

return M
