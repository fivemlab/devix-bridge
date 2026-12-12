-- devix-bridge · qs-inventory (sunucu)
local Bridge, U = ...
local qs = exports['qs-inventory']
local labels = {}

local M = {}

function M.AddItem(src, item, count, metadata)
    return qs:AddItem(src, item, count or 1, nil, metadata) == true
end

function M.RemoveItem(src, item, count, metadata, slot)
    return qs:RemoveItem(src, item, count or 1, slot, metadata) == true
end

function M.GetItemCount(src, item)
    return qs:GetItemTotalAmount(src, item) or 0
end

function M.CanCarryItem(src, item, count)
    return qs:CanCarryItem(src, item, count or 1) == true
end

function M.GetItemLabel(item)
    local l = labels[item]
    if l == nil then
        l = qs:GetItemLabel(item) or item
        labels[item] = l
    end
    return l
end

return M
