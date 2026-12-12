--[[ devix-bridge · oyuncu durumu kayıt defteri (sunucu)

    Bu resource'ta çalışan TEK kod budur ve sadece olaylarda çalışır (döngü yok, export yok).
    Framework'ün giriş / meslek / çete / mesai / çıkış olaylarını dinler ve:
      - Player(src).state.dvx = { cid, name, job = {...}, gang = {...} }   (istemciye de çoğaltılır)
      - GlobalState['dvx:duty:<meslek>'] = mesaideki kişi sayısı
    yazar. Tüketici scriptler bunları lib.lua üzerinden okur, framework'e çağrı yapmadan.
    Aynı anda sunucu tarafı olayları da tetiklenir:
      devix-bridge:loaded (src, data) · devix-bridge:unloaded (src) · devix-bridge:job (src, job, old) · devix-bridge:gang (src, gang, old)
]]

local FRAMEWORKS = { { 'devix', 'devix-core' }, { 'qbx', 'qbx_core' }, { 'qb', 'qb-core' }, { 'esx', 'es_extended' } }

local function detect()
    local forced = GetConvar('devix:framework', 'auto')
    if forced ~= 'auto' and forced ~= '' then return forced end
    for i = 1, #FRAMEWORKS do
        local s = GetResourceState(FRAMEWORKS[i][2])
        if s == 'started' or s == 'starting' then return FRAMEWORKS[i][1] end
    end
end

---------------------------------------------------------------------------
-- Mesai sayıları
---------------------------------------------------------------------------
local duty = {}          -- meslek -> sayı
local dutyKeys = {}      -- GlobalState'te kullanılan anahtarlar (yeniden başlatmada sıfırlamak için)

local function addDuty(job, delta)
    local n = (duty[job] or 0) + delta
    if n < 0 then n = 0 end
    duty[job] = n
    if not dutyKeys[job] then
        dutyKeys[job] = true
        local list = {}
        for k in pairs(dutyKeys) do list[#list + 1] = k end
        GlobalState:set('dvx:dutyKeys', list, true)
    end
    GlobalState:set('dvx:duty:' .. job, n, true)
end

local function onDuty(data)
    local j = data and data.job
    return j and j.duty and j.name or nil
end

---------------------------------------------------------------------------
-- Durum yazma
---------------------------------------------------------------------------
local current = {}       -- src -> son yazılan veri (statebag'i tekrar okumamak için)

local function sameGroup(a, b, withDuty)
    if a == nil or b == nil then return a == b end
    return a.name == b.name and a.grade == b.grade and (not withDuty or a.duty == b.duty)
end

local function set(src, data)
    src = tonumber(src)
    if not src then return end
    local old = current[src]

    local was, now = onDuty(old), onDuty(data)
    if was ~= now then
        if was then addDuty(was, -1) end
        if now then addDuty(now, 1) end
    end

    current[src] = data
    Player(src).state:set('dvx', data, true)

    if data and not old then
        TriggerEvent('devix-bridge:loaded', src, data)
    elseif old and not data then
        TriggerEvent('devix-bridge:unloaded', src)
    elseif old and data then
        if not sameGroup(old.job, data.job, true) then TriggerEvent('devix-bridge:job', src, data.job, old.job) end
        if not sameGroup(old.gang, data.gang) then TriggerEvent('devix-bridge:gang', src, data.gang, old.gang) end
    end
end

local function patch(src, key, value)
    src = tonumber(src)
    local old = src and current[src]
    if not old then return end
    local data = {}
    for k, v in pairs(old) do data[k] = v end
    data[key] = value
    set(src, data)
end

local function clear(src)
    src = tonumber(src)
    if src and current[src] then set(src, nil) end
end

AddEventHandler('playerDropped', function()
    local src = source
    local old = current[src]
    if not old then return end
    local was = onDuty(old)
    if was then addDuty(was, -1) end
    current[src] = nil
    TriggerEvent('devix-bridge:unloaded', src)
end)

---------------------------------------------------------------------------
-- Framework uyarlamaları
---------------------------------------------------------------------------
local function qbJob(job)
    if not job then return nil end
    local g = job.grade or {}
    return { name = job.name, label = job.label, grade = g.level or 0, gradeLabel = g.name, duty = job.onduty == true, boss = job.isboss == true }
end

local function qbGang(gang)
    if not gang or gang.name == 'none' then return nil end
    local g = gang.grade or {}
    return { name = gang.name, label = gang.label, grade = g.level or 0, gradeLabel = g.name, boss = gang.isboss == true }
end

local function fromQB(pd)
    if not pd or not pd.source then return nil end
    local ci = pd.charinfo or {}
    return pd.source, {
        cid = pd.citizenid,
        name = ((ci.firstname or '') .. ' ' .. (ci.lastname or '')):gsub('^%s+', ''):gsub('%s+$', ''),
        job = qbJob(pd.job),
        gang = qbGang(pd.gang),
    }
end

local function esxJob(job)
    if not job then return nil end
    return { name = job.name, label = job.label, grade = tonumber(job.grade) or 0, gradeLabel = job.grade_label,
             duty = job.onDuty ~= false, boss = job.grade_name == 'boss' }
end

local function fromESX(xp)
    if not xp or not xp.source then return nil end
    return xp.source, { cid = xp.identifier, name = xp.name, job = esxJob(xp.job) }
end

local adapters = {}

local function qbEvents()
    AddEventHandler('QBCore:Server:PlayerLoaded', function(player) set(fromQB(player and player.PlayerData)) end)
    AddEventHandler('QBCore:Server:OnJobUpdate', function(src, job) patch(src, 'job', qbJob(job)) end)
    AddEventHandler('QBCore:Server:OnGangUpdate', function(src, gang) patch(src, 'gang', qbGang(gang)) end)
    AddEventHandler('QBCore:Server:SetDuty', function(src, d)
        local old = current[tonumber(src)]
        if not old or not old.job then return end
        local job = {}
        for k, v in pairs(old.job) do job[k] = v end
        job.duty = d == true
        patch(src, 'job', job)
    end)
    AddEventHandler('QBCore:Server:OnPlayerUnload', clear)
end

function adapters.qbx()
    qbEvents()
    -- Bridge sonradan başlarsa içerideki oyuncuları bir kez topla
    local ok, all = pcall(exports.qbx_core.GetPlayersData, exports.qbx_core)
    if ok and type(all) == 'table' then
        for _, pd in pairs(all) do set(fromQB(pd)) end
    end
end

function adapters.qb()
    qbEvents()
    local ok, core = pcall(exports['qb-core'].GetCoreObject, exports['qb-core'])
    if ok and core then
        for _, player in pairs(core.Functions.GetQBPlayers() or {}) do set(fromQB(player.PlayerData)) end
    end
end

function adapters.esx()
    AddEventHandler('esx:playerLoaded', function(_, xPlayer) set(fromESX(xPlayer)) end)
    AddEventHandler('esx:setJob', function(src, job) patch(src, 'job', esxJob(job)) end)
    AddEventHandler('esx:playerLogout', clear)

    local ok, ESX = pcall(exports.es_extended.getSharedObject, exports.es_extended)
    if ok and ESX then
        for _, xPlayer in pairs(ESX.GetExtendedPlayers() or {}) do set(fromESX(xPlayer)) end
    end
end

-- devix-core statebag'i ve mesai sayılarını kendisi yazar; burada sadece bridge olayları iletilir.
function adapters.devix()
    local function state(src) return Player(src).state.dvx end
    AddEventHandler('devix-core:playerLoaded', function(src) TriggerEvent('devix-bridge:loaded', src, state(src)) end)
    AddEventHandler('devix-core:playerUnloaded', function(src) TriggerEvent('devix-bridge:unloaded', src) end)
    -- devix-core olaylarında meslek/çete qb biçimindedir; bridge biçimi statebag'de (olaydan önce yazılır)
    local function job(src)
        local s = state(src)
        if s then TriggerEvent('devix-bridge:job', src, s.job) end
    end
    AddEventHandler('devix-core:jobChange', job)
    AddEventHandler('devix-core:dutyChange', job)
    AddEventHandler('devix-core:gangChange', function(src)
        local s = state(src)
        if s then TriggerEvent('devix-bridge:gang', src, s.gang) end
    end)
end

---------------------------------------------------------------------------
-- Açılış
---------------------------------------------------------------------------
CreateThread(function()
    local fw = detect()

    -- Önceki çalışmadan kalan mesai sayılarını sıfırla (devix-core bunları kendisi yönetir)
    if fw ~= 'devix' then
        for _, job in ipairs(GlobalState['dvx:dutyKeys'] or {}) do GlobalState:set('dvx:duty:' .. job, 0, true) end
        GlobalState:set('dvx:dutyKeys', {}, true)
    end

    if not fw or not adapters[fw] then
        print('^3[devix-bridge] Desteklenen bir framework bulunamadı (devix-core, qbx_core, qb-core, es_extended).^0')
        return
    end
    adapters[fw]()
    print(('^2[devix-bridge] v%s · framework: %s^0'):format(GetResourceMetadata(GetCurrentResourceName(), 'version', 0) or '?', fw))
end)
