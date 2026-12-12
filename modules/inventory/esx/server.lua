-- devix-bridge · ESX varsayılan envanteri (sunucu)
-- ESX'in addInventoryItem/removeInventoryItem fonksiyonları sonuç döndürmez; kontrol burada yapılır.
local Bridge, U = ...

local M = {}

local function player(src)
    return U._getPlayer and U._getPlayer(src)
end

local function count(p, item)
    local it = p.getInventoryItem(item)
    return it and it.count or 0
end

function M.AddItem(src, item, n)
    local p = player(src)
    n = n or 1
    if not p or not p.canCarryItem(item, n) then return false end
    p.addInventoryItem(item, n)
    return true
end

function M.RemoveItem(src, item, n)
    local p = player(src)
    n = n or 1
    if not p or count(p, item) < n then return false end
    p.removeInventoryItem(item, n)
    return true
end

function M.GetItemCount(src, item)
    local p = player(src)
    return p and count(p, item) or 0
end

function M.CanCarryItem(src, item, n)
    local p = player(src)
    return p ~= nil and p.canCarryItem(item, n or 1) == true
end

function M.GetItemLabel(item)
    local esx = U._esx
    return esx and esx.GetItemLabel(item) or item
end

return M
