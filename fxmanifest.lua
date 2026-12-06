fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Prime Scoreboard'
description 'Prime Scoreboard - Sky Blue Glass - customizable color, key, mode, position & size'
version '1.1.0'

shared_script 'config.lua'
client_script 'client.lua'
server_scripts {
    'server.lua',
    'prime_version.lua',
}

ui_page 'html/index.html'
files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}
