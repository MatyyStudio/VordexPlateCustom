fx_version 'cerulean'
game 'gta5'

author 'Vordex Scripts'
description 'Custom SPZ s Discord integrací a limity'
version '1.0.0'

-- Načtení závislostí a konfigurace pro obě strany
shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

-- Klientská část
client_scripts {
    'client/main.lua'
}

-- Serverová část (včetně oxmysql)
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

-- Definice nutných resources, bez kterých se skript nespustí
dependencies {
    'ox_lib',
    'oxmysql'
}