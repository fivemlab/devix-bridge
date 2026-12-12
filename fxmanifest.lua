fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'devix-bridge'
author 'devix'
description 'ESX / qbx_core / qb-core uyumluluk katmanı. Tüketici scriptin içinde çalışır: @devix-bridge/lib.lua'
version '2.0.0'

-- Bu resource'un kendi sunucu tarafı sadece olay dinler (oyuncu durumu statebag'e, mesai sayıları GlobalState'e).
-- İstemci tarafında hiçbir şey çalıştırmaz.
server_script 'server/registry.lua'

-- Tüketiciler bu dosyaları kendi içlerinde yükler.
files {
    'lib.lua',
    'sql.lua',
    'modules/**/*.lua',
}
