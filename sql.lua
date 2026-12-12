-- devix · otomatik veritabanı kurulumu ve güncellemesi (sadece sunucu)
-- Kullanım (fxmanifest server_scripts): '@oxmysql/lib/MySQL.lua', '@devix-bridge/sql.lua', sonra kendi dosyaların.
--
--   DevixSQL.Migrate({
--       { version = 1, sql = { [[CREATE TABLE IF NOT EXISTS ...]] } },
--       { version = 2, sql = { [[ALTER TABLE x ADD COLUMN y INT NULL]] } },
--   })
--   DevixSQL.Await()   -- veritabanını kullanmadan önce (thread içinde)
--
-- Her resource'un uygulanmış sürümü `devix_schema` tablosunda tutulur; sadece eksik adımlar çalışır.
-- Elle kurulum için aynı şemanın son hâli resource'un sql/<ad>.sql dosyasındadır; o dosyayı çalıştırmış
-- bir sunucuda adımlar "zaten var" hatası verirse adım uygulanmış sayılır.
-- Sorgular burada sabittir; oyuncudan gelen değer hiçbir zaman SQL metnine eklenmez (her zaman `?` parametresi).

DevixSQL = DevixSQL or {}

local RESOURCE = GetCurrentResourceName()
local state = 'idle'        -- idle | running | ready | failed

-- Elle kurulmuş şemada tekrar çalışınca çıkan, zararsız hatalar
local HARMLESS = {
    'Duplicate column name',        -- 1060 sütun zaten var
    'Duplicate key name',           -- 1061 indeks zaten var
    'already exists',               -- 1050 tablo, 1826 yabancı anahtar
    "Can't DROP",                   -- 1091 silinecek şey zaten yok
}

local function harmless(err)
    err = tostring(err)
    for i = 1, #HARMLESS do if err:find(HARMLESS[i], 1, true) then return true end end
    return false
end

local function log(msg) print(('^3[%s:sql]^7 %s'):format(RESOURCE, msg)) end

local function run(statement)
    local ok, err = pcall(MySQL.query.await, statement)
    if ok or harmless(err) then return true end
    return false, err
end

function DevixSQL.Migrate(migrations)
    assert(type(migrations) == 'table' and #migrations > 0, 'DevixSQL.Migrate: adım listesi boş')
    for i = 1, #migrations do
        local v = migrations[i].version
        assert(math.type(v) == 'integer' and v == i, ('DevixSQL.Migrate: %d. adımın version değeri %d olmalı'):format(i, i))
    end
    state = 'running'
    CreateThread(function()
        local ok, err = run([[CREATE TABLE IF NOT EXISTS `devix_schema` (
            `resource` VARCHAR(64) NOT NULL, `version` INT UNSIGNED NOT NULL DEFAULT 0,
            `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (`resource`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci]])
        if not ok then
            state = 'failed'
            return log('^1Veritabanına bağlanılamadı ya da devix_schema oluşturulamadı: ' .. tostring(err))
        end

        local current = MySQL.scalar.await('SELECT version FROM devix_schema WHERE resource = ?', { RESOURCE }) or 0
        for i = current + 1, #migrations do
            local step = migrations[i]
            for s = 1, #step.sql do
                local done, e = run(step.sql[s])
                if not done then
                    state = 'failed'
                    return log(('^1Sürüm %d kurulamadı (%d. sorgu): %s^7\nResource durdurulmadı ama veritabanı işlemleri çalışmaz. sql/ klasöründeki dosyayı elle çalıştırıp resource\'u yeniden başlat.'):format(i, s, tostring(e)))
                end
            end
            MySQL.query.await('INSERT INTO devix_schema (resource, version) VALUES (?, ?) ON DUPLICATE KEY UPDATE version = VALUES(version)', { RESOURCE, i })
            log(('veritabanı sürüm %d kuruldu'):format(i))
        end
        state = 'ready'
    end)
end

-- Kurulum bitene kadar bekler. true: hazır, false: kurulum başarısız ya da zaman aşımı.
function DevixSQL.Await(timeoutMs)
    local limit = GetGameTimer() + (timeoutMs or 30000)
    while (state == 'running' or state == 'idle') and GetGameTimer() < limit do Wait(50) end
    return state == 'ready'
end

function DevixSQL.Ready() return state == 'ready' end
