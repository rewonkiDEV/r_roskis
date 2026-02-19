fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'rewonki'
description 'Simple script for hide/search items in dumpsters'
version '1.3.1'

client_scripts {
    'client/client.lua'
}

server_scripts {
    'server/server.lua',
    'server/functions.lua',
    '@oxmysql/lib/MySQL.lua'
}

shared_scripts {
    '@es_extended/imports.lua',
    'config.lua',
    '@ox_lib/init.lua'
}

dependencies {
    'ox_inventory',
    '/assetpacks'
}

-- Free to use in your projects, just give credit.
-- Made by rewonki-script / This is my first public release, be gentle :)
-- Discord link for support: https://discord.gg/pmkspcdU6w