-- devix-bridge · ox_inventory (sunucu)
local Bridge, U = ...
local ox = exports.ox_inventory
local labels = {}

local M = {}

function M.AddItem(src, item, count, metadata)
    return ox:AddItem(src, item, count or 1, metadata) == true
end

function M.RemoveItem(src, item, count, metadata, slot)
    return ox:RemoveItem(src, item, count or 1, metadata, slot) == true
end

function M.GetItemCount(src, item, metadata)
    return ox:GetItemCount(src, item, metadata) or 0
end

function M.CanCarryItem(src, item, count, metadata)
    return ox:CanCarryItem(src, item, count or 1, metadata) == true
end

-- Etiketler ilk istekte tek tek alınır ve önbellekte tutulur (tüm eşya listesi hiç kopyalanmaz).
function M.GetItemLabel(item)
    local l = labels[item]
    if l == nil then
        local data = ox:Items(item)
        l = data and data.label or item
        labels[item] = l
    end
    return l
end

return M
