fx_version 'cerulean'
game "gta5"
lua54 "true"

name "cali_fitbit"
author "CaliLifeRP"
version "1.0"

shared_scripts {
    'config.lua',
	'@ox_lib/init.lua',
}

client_script 'client/main.lua'

server_script 'server/main.lua'

ui_page 'html/index.html'

files {
    'html/*'
}