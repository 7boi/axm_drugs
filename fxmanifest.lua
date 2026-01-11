fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Axiom Studios'

description 'Drugs Script Custom for Atomic'

version '1.0.0'

files {
    'stream/*.ytd'
}

shared_scripts {
    '@lation_ui/init.lua',
    'config.lua'
}

client_scripts {
    'config/config.lua',
    'client/main.lua'
}

server_scripts {
    'config/config.lua',
    'server/main.lua'
}

escrow_ignore {
    'config.lua',
    'stream/drugs.ytd'
}