--[[ devix-bridge · tüketici kütüphanesi (v2)

    Kullanım, tüketici scriptin fxmanifest.lua dosyasında:
        dependency 'devix-bridge'
        shared_script '@devix-bridge/lib.lua'

    Bu dosya, onu ekleyen scriptin İÇİNDE çalışır. Framework ve sağlayıcılar (envanter, bildirim, target...)
    script açılırken bir kez seçilir, çağrılar doğrudan onlara gider. devix-bridge resource'una export çağrısı
    yapılmaz, bu yüzden bridge'in resmon'u artmaz.

    Oyuncu kimliği, adı, işi ve çetesi statebag'den okunur (Player(src).state.dvx / LocalPlayer.state.dvx).
    Bu okumalar framework'e hiç çağrı yapmaz.

    Seçimi elle zorlamak için (server.cfg):
        setr devix:framework   auto | qbx | qb | esx
        setr devix:inventory   auto | ox | qs | qb | esx
        setr devix:notify      auto | ox | qbx | qb | esx
        setr devix:target      auto | ox | qb
        setr devix:progress    auto | ox | qb
        setr devix:textui      auto | ox | qb | esx
        setr devix:appearance  auto | devix | illenium | qb | esx | none
]]

if rawget(_G, 'Bridge') then return end

local RES = 'devix-bridge'
local SIDE = IsDuplicityVersion() and 'server' or 'client'
local VERSION = '2.0.0'

local Bridge = { side = SIDE, version = VERSION }
_G.Bridge = Bridge

---------------------------------------------------------------------------
-- Sağlayıcı listesi: sıra = otomatik seçim önceliği
---------------------------------------------------------------------------
local KINDS = {
    { kind = 'framework', server = true, client = true,
      list = { { 'devix', 'devix-core' }, { 'qbx', 'qbx_core' }, { 'qb', 'qb-core' }, { 'esx', 'es_extended' } } },
    { kind = 'inventory', server = true,
      list = { { 'devix', 'devix-inventory' }, { 'ox', 'ox_inventory' }, { 'qs', 'qs-inventory' }, { 'qb', 'qb-inventory' } }, fallback = 'framework' },
    { kind = 'notify', server = true, client = true,
      list = { { 'ox', 'ox_lib' } }, fallback = 'framework' },
    { kind = 'target', client = true,
      list = { { 'ox', 'ox_target' }, { 'qb', 'qb-target' } } },
    { kind = 'progress', client = true,
      list = { { 'ox', 'ox_lib' }, { 'qb', 'progressbar' } } },
    { kind = 'textui', client = true,
      list = { { 'ox', 'ox_lib' } }, fallback = 'framework' },
    -- Araç anahtarı: anahtar scripti yoksa 'none' (her şey true döner, araç anahtarsız kullanılır)
    { kind = 'keys', server = true,
      list = { { 'qbx', 'qbx_vehiclekeys' }, { 'qb', 'qb-vehiclekeys' }, { 'wasabi', 'wasabi_carlock' },
               { 'renewed', 'Renewed-Vehiclekeys' }, { 'mrnewb', 'MrNewbVehicleKeys' }, { 'qs', 'qs-vehiclekeys' },
               { 'cd', 'cd_garage' }, { 'okok', 'okokGarage' } }, fallback = 'none' },
    -- Yakıt: 3. alan = ortak modül adı (aynı export'ları kullanan scriptler tek modülü paylaşır)
    { kind = 'fuel', server = true, client = true,
      list = { { 'ox', 'ox_fuel' }, { 'legacy', 'LegacyFuel', 'exports' }, { 'cdn', 'cdn-fuel', 'exports' },
               { 'ps', 'ps-fuel', 'exports' }, { 'lc', 'lc_fuel', 'exports' }, { 'renewed', 'Renewed-Fuel', 'exports' },
               { 'okok', 'okokGasStation', 'exports' }, { 'rcore', 'rcore_fuel', 'exports' } }, fallback = 'native' },
    -- Meslek / şirket kasası
    { kind = 'society', server = true,
      list = { { 'renewed', 'Renewed-Banking' }, { 'qb', 'qb-banking' }, { 'okok', 'okokBanking' }, { 'esx', 'esx_addonaccount' } } },
    -- Karakter seçimi (listeleme, oluşturma, giriş, silme): her zaman framework'ün modülü
    { kind = 'characters', server = true, client = true, list = {}, fallback = 'framework' },
    -- Karakter görünümü (önizleme ve ilk karakter düzenleyicisi). Yoksa 'none': cinsiyete göre varsayılan model
    { kind = 'appearance', server = true, client = true,
      list = { { 'devix', 'devix-appearance' }, { 'illenium', 'illenium-appearance' }, { 'qb', 'qb-clothing' }, { 'esx', 'skinchanger' } }, fallback = 'none' },
}

-- Her taraf için beklenen fonksiyonlar. Seçilen sağlayıcı birini vermezse uyarı veren bir yer tutucu konur.
local API = {
    server = {
        framework = { 'GetMoney', 'AddMoney', 'RemoveMoney', 'SetMoney', 'SetJob', 'GetMetadata', 'SetMetadata', 'RegisterUsableItem' },
        inventory = { 'AddItem', 'RemoveItem', 'GetItemCount', 'CanCarryItem', 'GetItemLabel' },
        notify = { 'Notify' },
        keys = { 'GiveKeys', 'RemoveKeys' },
        fuel = { 'SetFuel', 'GetFuel' },
        society = { 'GetSocietyMoney', 'AddSocietyMoney', 'RemoveSocietyMoney' },
        characters = { 'GetCharacters', 'LoginCharacter', 'CreateCharacter', 'DeleteCharacter', 'LogoutCharacter' },
        appearance = { 'GetAppearance' },
    },
    client = {
        fuel = { 'SetFuel', 'GetFuel' },
        notify = { 'Notify' },
        target = { 'AddBoxZone', 'RemoveZone', 'AddLocalEntity', 'RemoveLocalEntity', 'AddModel', 'RemoveModel' },
        progress = { 'Progress' },
        textui = { 'ShowTextUI', 'HideTextUI' },
        characters = { 'FrameworkSpawns', 'SelfStart', 'AfterSpawn', 'OnLogout', 'QuietSpawn' },
        appearance = { 'ApplyAppearance', 'OpenAppearanceCreator' },
    },
}

local KIND_BY_NAME, WATCH = {}, {}
for i = 1, #KINDS do
    local k = KINDS[i]
    KIND_BY_NAME[k.kind] = k
    for j = 1, #k.list do
        local res = k.list[j][2]
        WATCH[res] = WATCH[res] or {}
        WATCH[res][#WATCH[res] + 1] = k.kind
    end
end

---------------------------------------------------------------------------
-- Yardımcılar (modüllere de verilir)
---------------------------------------------------------------------------
local U = {}
local warned = {}

function U.warn(key, msg)
    if warned[key] then return end
    warned[key] = true
    print(('^3[devix-bridge] %s^0'):format(msg))
end

-- Plaka: verilmişse onu, yoksa araçtan okur (iki tarafta da çalışır)
function U.plate(vehicle, plate)
    if plate and plate ~= '' then return plate end
    if vehicle and vehicle ~= 0 and DoesEntityExist(vehicle) then
        return (GetVehicleNumberPlateText(vehicle):gsub('^%s+', ''):gsub('%s+$', ''))
    end
end

function U.started(res)
    local s = GetResourceState(res)
    return s == 'started' or s == 'starting'
end

---------------------------------------------------------------------------
-- Modül yükleme
---------------------------------------------------------------------------
local loaded = {}   -- kind -> { [fnName] = true }
local modules = {}  -- kind -> modülün döndürdüğü tablo ('_unload' ve '_' ile başlayan iç fonksiyonlar için)

-- Dönüş: sağlayıcı adı, modül klasörü, sağlayıcının resource adı
local function pick(k)
    local forced = GetConvar('devix:' .. k.kind, 'auto')
    if forced ~= 'auto' and forced ~= '' then
        for i = 1, #k.list do
            local e = k.list[i]
            if e[1] == forced then return e[1], e[3] or e[1], e[2] end
        end
        return forced, forced, nil
    end
    for i = 1, #k.list do
        local e = k.list[i]
        if U.started(e[2]) then return e[1], e[3] or e[1], e[2] end
    end
    local fb = k.fallback == 'framework' and Bridge.framework or k.fallback
    return fb, fb, nil
end

local function stubs(kind)
    local names = API[SIDE][kind]
    if not names then return end
    for i = 1, #names do
        local fn = names[i]
        if Bridge[fn] == nil then
            Bridge[fn] = function()
                U.warn('stub:' .. fn, ('%s() bu sunucuda kullanılamıyor: %s sağlayıcısı yok (%s).'):format(fn, kind, SIDE))
                return nil
            end
            loaded[kind][fn] = true
        end
    end
end

local function loadKind(kind)
    local k = KIND_BY_NAME[kind]
    if not k[SIDE] then return end

    -- Öncekini temizle
    local prev = modules[kind]
    if prev then
        if prev._unload then prev._unload() end
        for fn in pairs(prev) do
            if fn:sub(1, 1) == '_' then U[fn] = nil end
        end
    end
    modules[kind] = nil
    if loaded[kind] then
        for fn in pairs(loaded[kind]) do Bridge[fn] = nil end
    end
    loaded[kind] = {}

    local name, module, resource = pick(k)
    Bridge[kind] = name

    if name then
        local path = ('modules/%s/%s/%s.lua'):format(kind, module, SIDE)
        local code = LoadResourceFile(RES, path)
        if code then
            local chunk, err = load(code, ('@@%s/%s'):format(RES, path))
            if not chunk then error(('[devix-bridge] %s: %s'):format(path, err), 0) end
            local api = chunk(Bridge, U, resource) or {}
            modules[kind] = api
            for fn, impl in pairs(api) do
                if fn:sub(1, 1) == '_' then
                    -- İç yardımcı: diğer modüller U üzerinden kullanır (ör. U._getPlayer)
                    if fn ~= '_unload' then U[fn] = impl end
                else
                    Bridge[fn] = impl
                    loaded[kind][fn] = true
                end
            end
        else
            U.warn('missing:' .. kind .. name, ('%s sağlayıcısı "%s" desteklenmiyor (%s).'):format(kind, name, SIDE))
        end
    end

    stubs(kind)
end

local function loadAll()
    for i = 1, #KINDS do loadKind(KINDS[i].kind) end
end

-- Bir sağlayıcı sonradan başlar ya da durursa sadece ilgili türü yeniden kur.
-- Framework değişirse hepsini yeniden kur (yedek sağlayıcılar framework'e bağlı).
local function onProviderChange(res)
    local kinds = WATCH[res]
    if not kinds then return end
    for i = 1, #kinds do
        if kinds[i] == 'framework' then
            if pick(KIND_BY_NAME.framework) ~= Bridge.framework then return loadAll() end
        else
            loadKind(kinds[i])
        end
    end
end

AddEventHandler('onResourceStart', onProviderChange)
AddEventHandler('onResourceStop', onProviderChange)

---------------------------------------------------------------------------
-- Oyuncu durumu: statebag okumaları (framework'e çağrı yok)
--   dvx = { cid, name, job = { name, label, grade, gradeLabel, duty, boss }, gang = { name, label, grade, boss } }
---------------------------------------------------------------------------
local function hasJob(state, jobs, minGrade, onDuty)
    local job = state and state.job
    if not job then return false end
    if type(jobs) == 'table' then
        local found = false
        for i = 1, #jobs do if jobs[i] == job.name then found = true break end end
        if not found then return false end
    elseif job.name ~= jobs then
        return false
    end
    if minGrade and (job.grade or 0) < minGrade then return false end
    if onDuty and not job.duty then return false end
    return true
end

function Bridge.GetDutyCount(job)
    return GlobalState['dvx:duty:' .. job] or 0
end

if SIDE == 'server' then
    local function st(src)
        return Player(src).state.dvx
    end

    function Bridge.IsLoggedIn(src) return st(src) ~= nil end
    function Bridge.GetPlayerData(src) return st(src) end
    function Bridge.GetIdentifier(src) local s = st(src) return s and s.cid end
    function Bridge.GetName(src) local s = st(src) return s and s.name end
    function Bridge.GetJob(src) local s = st(src) return s and s.job end
    function Bridge.GetGang(src) local s = st(src) return s and s.gang end
    function Bridge.HasJob(src, jobs, minGrade, onDuty) return hasJob(st(src), jobs, minGrade, onDuty) end

    function Bridge.HasItem(src, item, count)
        return (Bridge.GetItemCount(src, item) or 0) >= (count or 1)
    end

    -- Olaylar: loaded (src, data) · unloaded (src) · job (src, job, oldJob) · gang (src, gang, oldGang)
    function Bridge.On(event, fn)
        return AddEventHandler('devix-bridge:' .. event, fn)
    end
else
    local function st() return LocalPlayer.state.dvx end

    function Bridge.IsLoggedIn() return st() ~= nil end
    function Bridge.GetPlayerData() return st() end
    function Bridge.GetIdentifier() local s = st() return s and s.cid end
    function Bridge.GetName() local s = st() return s and s.name end
    function Bridge.GetJob() local s = st() return s and s.job end
    function Bridge.GetGang() local s = st() return s and s.gang end
    function Bridge.HasJob(jobs, minGrade, onDuty) return hasJob(st(), jobs, minGrade, onDuty) end

    -- Olaylar: loaded (data) · unloaded () · job (job, oldJob) · gang (gang, oldGang)
    -- Tek bir statebag dinleyicisi, ilk Bridge.On çağrısında kurulur.
    local listeners = { loaded = {}, unloaded = {}, job = {}, gang = {} }
    local last, watching = nil, false

    local function emit(event, a, b)
        local l = listeners[event]
        for i = 1, #l do l[i](a, b) end
    end

    local function differs(a, b, gradeOnly)
        a, b = a or {}, b or {}
        return a.name ~= b.name or a.grade ~= b.grade or (not gradeOnly and a.duty ~= b.duty)
    end

    local function watch()
        if watching then return end
        watching = true
        last = st()
        AddStateBagChangeHandler('dvx', ('player:%d'):format(GetPlayerServerId(PlayerId())), function(_, _, value)
            local prev = last
            last = value
            if value and not prev then
                emit('loaded', value)
            elseif prev and not value then
                emit('unloaded')
            elseif value and prev then
                if differs(value.job, prev.job) then emit('job', value.job, prev.job) end
                if differs(value.gang, prev.gang, true) then emit('gang', value.gang, prev.gang) end
            end
        end)
    end

    function Bridge.On(event, fn)
        local l = listeners[event]
        if not l then error(('[devix-bridge] bilinmeyen olay: %s'):format(tostring(event)), 2) end
        watch()
        l[#l + 1] = fn
        if event == 'loaded' and last then fn(last) end
    end
end

loadAll()
