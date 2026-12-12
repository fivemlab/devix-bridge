-- devix-bridge · qb-inventory (sunucu, v2 export'ları)
local Bridge, U = ...
local inv = exports['qb-inventory']
local labels, items = {}, nil

local M = {}

function M.AddItem(src, item, count, metadata)
    return inv:AddItem(src, item, count or 1, false, metadata, 'devix-bridge') == true
end

function M.RemoveItem(src, item, count, metadata, slot)
    return inv:RemoveItem(src, item, count or 1, slot or false, 'devix-bridge') == true
end

function M.GetItemCount(src, item)
    return inv:GetItemCount(src, item) or 0
end

function M.CanCarryItem(src, item, count)
    return inv:CanAddItem(src, item, count or 1) == true
end

-- qb-inventory etiket vermez; eşya listesi qb-core'dan bir kez alınır.
function M.GetItemLabel(item)
    local l = labels[item]
    if l == nil then
        if not items then
            local ok, core = pcall(exports['qb-core'].GetCoreObject, exports['qb-core'])
            items = ok and core and core.Shared and core.Shared.Items or {}
        end
        local data = items[item]
        l = data and data.label or item
        labels[item] = l
    end
    return l
end

return M
