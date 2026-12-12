-- devix-bridge · karakterler · es_extended (sunucu)
-- Gerekli: es_extended/shared/config/main.lua → Config.Multichar = true
--          (esx_multicharacter kurulu değilse ESX bunu kendisi false yapar; elle true yazın)
--          esx_multicharacter ve esx_identity kapalı olmalı, bu script devralır.
-- Kimlik biçimi esx_multicharacter ile aynıdır: "<önek><slot>:<lisans>" (varsayılan önek: char)
-- Tüketici scriptin sunucu tarafında oxmysql yüklü olmalı: server_script '@oxmysql/lib/MySQL.lua'
local Bridge, U = ...
local ESX = exports.es_extended:getSharedObject()

local PREFIX = GetConvar('devix:esx_prefix', 'char')
-- esx_identity varsayılanı gün/ay/yıl; farklıysa: setr devix:esx_dob "YYYY-MM-DD"
local DOB = GetConvar('devix:esx_dob', 'DD/MM/YYYY')
-- Karakter silinince temizlenecek tablolar (tablo:sütun, virgülle). users her zaman silinir.
local DELETE_TABLES = GetConvar('devix:esx_delete', 'owned_vehicles:owner,user_licenses:owner')

local function license(src)
    return ESX.GetIdentifier(src)
end

local function idOf(src, slot)
    return ('%s%d:%s'):format(PREFIX, slot, license(src))
end

-- ESX tarih biçimi <-> YYYY-MM-DD
local function toEsxDate(iso)
    local y, m, d = iso:match('^(%d+)%-(%d+)%-(%d+)$')
    return (DOB:gsub('YYYY', y):gsub('MM', m):gsub('DD', d))
end

local function fromEsxDate(s)
    if type(s) ~= 'string' then return nil end
    local y, m, d = s:match('^(%d%d%d%d)%-(%d%d)%-(%d%d)$')
    if y then return s end
    local a, b, c = s:match('^(%d+)[/%.%-](%d+)[/%.%-](%d+)$')
    if not a then return nil end
    if DOB:sub(1, 2) == 'MM' then return ('%04d-%02d-%02d'):format(c, a, b) end
    return ('%04d-%02d-%02d'):format(c, b, a)
end

local function decode(v)
    if type(v) ~= 'string' or v == '' then return nil end
    local ok, r = pcall(json.decode, v)
    return ok and r or nil
end

local M = {}

function M.GetCharacters(src)
    local pattern = PREFIX .. '%:' .. license(src)
    local rows = MySQL.query.await([[SELECT identifier, accounts, job, job_grade, firstname, lastname, dateofbirth, sex,
        position FROM users WHERE identifier LIKE ?]], { pattern }) or {}
    local out = {}
    for i = 1, #rows do
        local r = rows[i]
        local slot = tonumber(r.identifier:sub(#PREFIX + 1, (r.identifier:find(':') or 0) - 1))
        if slot then
            local acc = decode(r.accounts) or {}
            local pos = decode(r.position)
            local jobName, grade = r.job or 'unemployed', tonumber(r.job_grade) or 0
            local j = ESX.Jobs and ESX.Jobs[jobName]
            local g = j and j.grades and j.grades[tostring(grade)]
            out[#out + 1] = {
                cid = r.identifier, slot = slot,
                firstname = r.firstname, lastname = r.lastname, birthdate = fromEsxDate(r.dateofbirth),
                gender = r.sex == 'f' and 1 or 0, nationality = nil,
                job = { name = jobName, label = j and j.label or jobName, grade = grade, gradeLabel = g and g.label or '' },
                cash = acc.money or 0, bank = acc.bank or 0, lastPlayed = nil,
                position = type(pos) == 'table' and pos.x and { x = pos.x, y = pos.y, z = pos.z, w = pos.heading or 0.0 } or nil,
            }
        end
    end
    table.sort(out, function(a, b) return a.slot < b.slot end)
    return out, nil
end

local function slotOf(src, cid)
    if type(cid) ~= 'string' then return nil end
    local slot = tonumber(cid:match('^' .. PREFIX .. '(%d+):'))
    if not slot or cid ~= idOf(src, slot) then return nil end   -- başkasının karakteri olamaz
    return slot
end

function M.LoginCharacter(src, cid, spawn)
    local slot = slotOf(src, cid)
    if not slot then return false, 'not_found' end
    if ESX.GetPlayerFromIdentifier(cid) then return false, 'in_use' end
    TriggerEvent('esx:onPlayerJoined', src, PREFIX .. slot)
    return true
end

function M.CreateCharacter(src, data, spawn, maxSlots)
    local slot = math.tointeger(tonumber(data.slot))
    if not slot or slot < 1 or (maxSlots and slot > maxSlots) then return nil, 'invalid_slot' end
    if MySQL.scalar.await('SELECT 1 FROM users WHERE identifier = ?', { idOf(src, slot) }) then return nil, 'slot_taken' end
    TriggerEvent('esx:onPlayerJoined', src, PREFIX .. slot, {
        firstname = data.firstname, lastname = data.lastname,
        dateofbirth = toEsxDate(data.birthdate), sex = data.gender == 1 and 'f' or 'm',
        height = math.tointeger(tonumber(data.height)) or 180,
    })
    return idOf(src, slot)
end

function M.DeleteCharacter(src, cid)
    if not slotOf(src, cid) or ESX.GetPlayerFromIdentifier(cid) then return false end
    local queries = { { query = 'DELETE FROM users WHERE identifier = ?', values = { cid } } }
    for entry in DELETE_TABLES:gmatch('[^,]+') do
        local t, c = entry:match('^%s*([%w_]+):([%w_]+)%s*$')
        if t and MySQL.scalar.await('SELECT 1 FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = ?', { t }) then
            queries[#queries + 1] = { query = ('DELETE FROM `%s` WHERE `%s` = ?'):format(t, c), values = { cid } }
        end
    end
    return MySQL.transaction.await(queries) == true
end

function M.LogoutCharacter(src)
    TriggerEvent('esx:playerLogout', src)
    return true
end

return M
