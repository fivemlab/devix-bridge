-- devix-bridge · karakterler · qb-core (sunucu)
-- Gerekli: qb-multicharacter kapalı olmalı (server.cfg'den çıkar), bu script devralır.
-- Tüketici scriptin sunucu tarafında oxmysql yüklü olmalı: server_script '@oxmysql/lib/MySQL.lua'
local Bridge, U = ...
local QBCore = exports['qb-core']:GetCoreObject()

local function licenses(src)
    return GetPlayerIdentifierByType(src, 'license2'), GetPlayerIdentifierByType(src, 'license')
end

local function decode(v)
    if type(v) ~= 'string' or v == '' then return type(v) == 'table' and v or nil end
    local ok, r = pcall(json.decode, v)
    return ok and r or nil
end

local function position(raw)
    local p = decode(raw)
    if type(p) == 'table' and p.x then return { x = p.x, y = p.y, z = p.z, w = p.w or 0.0 } end
end

local M = {}

function M.GetCharacters(src)
    local l2, l = licenses(src)
    local rows = MySQL.query.await([[SELECT citizenid, cid, charinfo, money, job, position, UNIX_TIMESTAMP(last_updated) AS last
        FROM players WHERE license = ? OR license = ? ORDER BY cid]], { l, l2 or l }) or {}
    local out = {}
    for i = 1, #rows do
        local r = rows[i]
        local ci, money, job = decode(r.charinfo) or {}, decode(r.money) or {}, decode(r.job) or {}
        out[#out + 1] = {
            cid = r.citizenid, slot = tonumber(r.cid) or i,
            firstname = ci.firstname, lastname = ci.lastname, birthdate = ci.birthdate,
            gender = tonumber(ci.gender) == 1 and 1 or 0, nationality = ci.nationality,
            job = { name = job.name or 'unemployed', label = job.label or job.name or '', grade = job.grade and job.grade.level or 0,
                    gradeLabel = job.grade and job.grade.name or '' },
            cash = money.cash or 0, bank = money.bank or 0,
            lastPlayed = r.last, position = position(r.position),
        }
    end
    return out, nil
end

local function owns(src, cid)
    local l2, l = licenses(src)
    return MySQL.scalar.await('SELECT 1 FROM players WHERE citizenid = ? AND (license = ? OR license = ?)', { cid, l, l2 or l }) ~= nil
end

function M.LoginCharacter(src, cid, spawn)
    if type(cid) ~= 'string' or not owns(src, cid) then return false, 'not_found' end
    if not QBCore.Player.Login(src, cid) then return false, 'login_failed' end
    return true
end

function M.CreateCharacter(src, data, spawn, maxSlots)
    local l2, l = licenses(src)
    local count = MySQL.scalar.await('SELECT COUNT(*) FROM players WHERE license = ? OR license = ?', { l, l2 or l }) or 0
    if maxSlots and count >= maxSlots then return nil, 'no_slot' end
    local newData = { cid = data.slot, charinfo = {
        firstname = data.firstname, lastname = data.lastname, birthdate = data.birthdate,
        gender = data.gender == 1 and 1 or 0, nationality = data.nationality, cid = data.slot,
    } }
    local ok = QBCore.Player.Login(src, false, newData)
    if not ok then return nil, 'login_failed' end
    local cid = Player(src).state.dvx and Player(src).state.dvx.cid
    if not cid then
        local p = QBCore.Functions.GetPlayer(src)
        cid = p and p.PlayerData and p.PlayerData.citizenid
    end
    return cid or true
end

function M.DeleteCharacter(src, cid)
    if type(cid) ~= 'string' or not owns(src, cid) then return false end
    QBCore.Player.DeleteCharacter(src, cid)
    return true
end

function M.LogoutCharacter(src)
    QBCore.Player.Logout(src)
    return true
end

return M
