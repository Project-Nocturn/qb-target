fx_version 'cerulean'
game 'gta5'

author 'Nocturn'
description 'qb-target wrapper for ContextMenu'
version '1.0.0'

client_scripts {
    '@PolyZone/client.lua',
    '@PolyZone/BoxZone.lua',
    '@PolyZone/EntityZone.lua',
    '@PolyZone/CircleZone.lua',
    '@PolyZone/ComboZone.lua',
    'client/main.lua',
    'client/defaults.lua'
}

exports {
    'AddTargetEntity',
    'AddTargetModel',
    'AddTargetBone',
    'AddCircleZone',
    'AddBoxZone',
    'AddPolyZone',
    'AddComboZone',
    'AddEntityZone',
    'RemoveTargetBone',
    'RemoveTargetEntity',
    'RemoveTargetModel',
    'RemoveZone',
    'AddGlobalObject',
    'AddGlobalPed',
    'AddGlobalVehicle',
    'AddGlobalPlayer'
}
