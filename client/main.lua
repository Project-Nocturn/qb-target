local QBCore = exports['qb-core']:GetCoreObject()
PlayerData = QBCore.Functions.GetPlayerData() or {}

Models = {}
Entities = {}
Bones = {}
Zones = {}
Globals = {
    Player = {},
    Ped = {},
    Vehicle = {},
    Object = {}
}

-- Helpers
local function joaat(s)
    return type(s) == 'string' and GetHashKey(s) or s
end
local function JobCheck(job)
    if not job then return true end
    if not PlayerData or not PlayerData.job then return false end
    if type(job) == 'table' then
        for j, grade in pairs(job) do
            if type(j) == 'number' then -- Array of jobs
                if PlayerData.job.name == grade then return true end
            else -- Job with grade
                if PlayerData.job.name == j and PlayerData.job.grade and PlayerData.job.grade.level >= (grade or 0) then
                    return true
                end
            end
        end
    elseif job == 'all' or job == PlayerData.job.name then
        return true
    end
    return false
end

local function GangCheck(gang)
    if not gang then return true end
    if not PlayerData or not PlayerData.gang then return false end
    if type(gang) == 'table' then
        for g, grade in pairs(gang) do
            if type(g) == 'number' then
                if PlayerData.gang.name == grade then return true end
            else
                if PlayerData.gang.name == g and PlayerData.gang.grade and PlayerData.gang.grade.level >= (grade or 0) then
                    return true
                end
            end
        end
    elseif gang == 'all' or gang == PlayerData.gang.name then
        return true
    end
    return false
end

local function ItemCheck(item)
    if not item then return true end
    return QBCore.Functions.HasItem(item)
end

local function CheckOption(option, entity, distance, globalConfig)
    if type(option) ~= 'table' then return false end
    
    -- Check global requirements first if they exist
    if globalConfig then
        if globalConfig.job and not JobCheck(globalConfig.job) then return false end
        if globalConfig.gang and not GangCheck(globalConfig.gang) then return false end
        if globalConfig.item and not ItemCheck(globalConfig.item) then return false end
        if globalConfig.citizenid then
            local cid = globalConfig.citizenid
            if type(cid) == 'table' then
                local found = false
                for _, id in pairs(cid) do if PlayerData.citizenid == id then found = true; break end end
                if not found then return false end
            else
                if PlayerData.citizenid ~= cid then return false end
            end
        end
        if globalConfig.canInteract then
            local success, result = pcall(globalConfig.canInteract, entity, distance, globalConfig)
            if success and not result then return false end
        end
    end

    -- Check option-specific requirements
    if option.job and not JobCheck(option.job) then return false end
    if option.gang and not GangCheck(option.gang) then return false end
    if option.item and not ItemCheck(option.item) then return false end
    if option.citizenid then
        if type(option.citizenid) == 'table' then
            local found = false
            for _, id in pairs(option.citizenid) do
                if PlayerData.citizenid == id then found = true; break end
            end
            if not found then return false end
        else
            if PlayerData.citizenid ~= option.citizenid then return false end
        end
    end
    if option.canInteract then
        local success, result = pcall(option.canInteract, entity, distance, option)
        if not success or not result then return false end
    end
    return true
end

-- Exported Functions
function AddTargetEntity(entities, parameters)
    entities = type(entities) == 'table' and entities or {entities}
    for _, entity in pairs(entities) do
        local target = entity
        if DoesEntityExist(entity) and NetworkGetEntityIsNetworked(entity) then
            target = NetworkGetNetworkIdFromEntity(entity)
        end
        if not Entities[target] then Entities[target] = {} end
        table.insert(Entities[target], parameters)
    end
end

function AddTargetModel(models, parameters)
    models = type(models) == 'table' and models or {models}
    for _, model in pairs(models) do
        local hash = joaat(model)
        if not Models[hash] then Models[hash] = {} end
        table.insert(Models[hash], parameters)
    end
end

function AddTargetBone(bones, parameters)
    bones = type(bones) == 'table' and bones or {bones}
    for _, bone in pairs(bones) do
        if not Bones[bone] then Bones[bone] = {} end
        table.insert(Bones[bone], parameters)
    end
end

function AddBoxZone(name, coords, length, width, options, targetOptions)
    Zones[name] = BoxZone:Create(coords, length, width, options)
    Zones[name].targetOptions = targetOptions
end

function AddCircleZone(name, coords, radius, options, targetOptions)
    Zones[name] = CircleZone:Create(coords, radius, options)
    Zones[name].targetOptions = targetOptions
end

function AddPolyZone(name, points, options, targetOptions)
    Zones[name] = PolyZone:Create(points, options)
    Zones[name].targetOptions = targetOptions
end

function AddComboZone(zones, options, targetOptions)
    local name = options.name or ("combo_" .. math.random(1000, 9999))
    Zones[name] = ComboZone:Create(zones, options)
    Zones[name].targetOptions = targetOptions
end

function AddEntityZone(name, entity, options, targetOptions)
    Zones[name] = EntityZone:Create(entity, options)
    Zones[name].targetOptions = targetOptions
end

function AddGlobalObject(options) table.insert(Globals.Object, options) end
function AddGlobalPed(options) table.insert(Globals.Ped, options) end
function AddGlobalVehicle(options) table.insert(Globals.Vehicle, options) end
function AddGlobalPlayer(options) table.insert(Globals.Player, options) end

function RemoveTargetEntity(entities)
    entities = type(entities) == 'table' and entities or {entities}
    for _, entity in pairs(entities) do 
        local target = entity
        if DoesEntityExist(entity) and NetworkGetEntityIsNetworked(entity) then
            target = NetworkGetNetworkIdFromEntity(entity)
        end
        Entities[target] = nil 
    end
end

function RemoveTargetModel(models)
    models = type(models) == 'table' and models or {models}
    for _, model in pairs(models) do Models[joaat(model)] = nil end
end

function RemoveTargetBone(bones)
    bones = type(bones) == 'table' and bones or {bones}
    for _, bone in pairs(bones) do Bones[bone] = nil end
end

function RemoveZone(name)
    if Zones[name] then
        Zones[name]:destroy()
        Zones[name] = nil
    end
end

local function GetOptionLabel(option, entity)
    if not option then return "MISSING_TEXT" end
    
    -- Handle dynamic labels (labels table with conditions)
    if option.labels and type(option.labels) == 'table' then
        for _, labelData in pairs(option.labels) do
            if labelData.condition then
                local success, result = pcall(labelData.condition, entity)
                if success and result then
                    return labelData.label or "MISSING_TEXT"
                end
            else
                return labelData.label or "MISSING_TEXT"
            end
        end
    end
    
    -- Handle standard label
    local label = option.label or option.txt
    if not label then
        print("^3[qb-target] Warning: Option missing label/txt:^7", json.encode(option))
        return "Option Sans Nom"
    end
    return label
end

-- Integration with ContextMenu
local function CreateMenuFromOptions(options, entity, distance, parentMenuId, globalConfig)
    if not options or type(options) ~= 'table' then return end
    for _, option in pairs(options) do
        if type(option) == 'table' and CheckOption(option, entity, distance, globalConfig) then
            local label = GetOptionLabel(option, entity)
            if option.subOptions then
                local submenuId, itemId = exports['ContextMenu']:AddSubmenu(parentMenuId, label)
                CreateMenuFromOptions(option.subOptions, entity, distance, submenuId, globalConfig)
            else
                exports['ContextMenu']:AddItem(parentMenuId, label, function()
                    local data = {}
                    for k, v in pairs(option) do data[k] = v end
                    data.entity = entity

                    if option.action then
                        local success, err = pcall(option.action, entity)
                        if not success then
                            print("^1[qb-target] Error executing action for option '" .. tostring(label) .. "': " .. tostring(err) .. "^7")
                        end
                    elseif option.event then
                        local target = option.type or "client"
                        if target == "client" then
                            TriggerEvent(option.event, data)
                        elseif target == "server" then
                            TriggerServerEvent(option.event, data)
                        elseif target == "command" then
                            ExecuteCommand(option.event)
                        else
                            TriggerEvent(option.event, data)
                        end
                    end
                end)
            end
        end
    end
end

-- Native Protection Helpers
local function IsValidEntity(entity)
    if not entity or entity == 0 or type(entity) ~= 'number' then return false end
    if not DoesEntityExist(entity) then return false end
    return true
end

local function SafeGetEntityModel(entity)
    if not IsValidEntity(entity) then return nil end
    local success, model = pcall(GetEntityModel, entity)
    return success and model or nil
end

local function SafeGetEntityType(entity)
    if not IsValidEntity(entity) then return 0 end
    local success, type = pcall(GetEntityType, entity)
    return success and type or 0
end

local function SafeGetEntityCoords(entity)
    if not IsValidEntity(entity) then return vec3(0,0,0) end
    local success, coords = pcall(GetEntityCoords, entity)
    return success and coords or vec3(0,0,0)
end

local function OnContextMenu(screenPosition, hitSomething, worldPosition, hitEntity, normalDirection)
    if not worldPosition then return end
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    
    -- 1. Check Zones
    for name, zone in pairs(Zones) do
        if zone and zone.isPointInside and zone:isPointInside(worldPosition) then
            local zoneDistance = #(playerCoords - (zone.center or worldPosition))
            if zoneDistance <= (zone.targetOptions.distance or 2.5) then
                CreateMenuFromOptions(zone.targetOptions.options, nil, zoneDistance, 0, zone.targetOptions)
            end
        end
    end

    -- 2. Check Entities
    if hitSomething and IsValidEntity(hitEntity) then
        local model = SafeGetEntityModel(hitEntity)
        if not model then return end

        local entityCoords = SafeGetEntityCoords(hitEntity)
        local entityDistance = #(playerCoords - entityCoords)
        
        -- Model options
        if Models[model] then
            for _, data in pairs(Models[model]) do
                if entityDistance <= (data.distance or 2.5) then
                    CreateMenuFromOptions(data.options, hitEntity, entityDistance, 0, data)
                end
            end
        end

        -- Bone options
        for bone, dataList in pairs(Bones) do
            local successBone, boneIndex = pcall(GetEntityBoneIndexByName, hitEntity, bone)
            if successBone and boneIndex ~= -1 then
                local successPos, boneCoords = pcall(GetWorldPositionOfEntityBone, hitEntity, boneIndex)
                if successPos then
                    local boneDistance = #(worldPosition - boneCoords)
                    if boneDistance <= 0.5 then -- Threshold for bone selection
                        for _, data in pairs(dataList) do
                            if entityDistance <= (data.distance or 2.5) then
                                CreateMenuFromOptions(data.options, hitEntity, entityDistance, 0, data)
                            end
                        end
                    end
                end
            end
        end

        -- Specific entity options
        local entList = {hitEntity}
        local successNet, isNetworked = pcall(NetworkGetEntityIsNetworked, hitEntity)
        if successNet and isNetworked then
            local successId, netId = pcall(NetworkGetNetworkIdFromEntity, hitEntity)
            if successId then table.insert(entList, netId) end
        end

        for _, entId in pairs(entList) do
            if Entities[entId] then
                for _, data in pairs(Entities[entId]) do
                    if entityDistance <= (data.distance or 2.5) then
                        CreateMenuFromOptions(data.options, hitEntity, entityDistance, 0, data)
                    end
                end
            end
        end

        -- Global options
        local entityType = SafeGetEntityType(hitEntity)
        if entityType == 1 then -- Ped
            local successPlayer, isPlayer = pcall(IsPedAPlayer, hitEntity)
            if successPlayer and isPlayer then
                for _, data in pairs(Globals.Player) do
                    if entityDistance <= (data.distance or 2.5) then
                        CreateMenuFromOptions(data.options, hitEntity, entityDistance, 0, data)
                    end
                end
            else
                for _, data in pairs(Globals.Ped) do
                    if entityDistance <= (data.distance or 2.5) then
                        CreateMenuFromOptions(data.options, hitEntity, entityDistance, 0, data)
                    end
                end
            end
        elseif entityType == 2 then -- Vehicle
            for _, data in pairs(Globals.Vehicle) do
                if entityDistance <= (data.distance or 2.5) then
                    CreateMenuFromOptions(data.options, hitEntity, entityDistance, 0, data)
                end
            end
        elseif entityType == 3 then -- Object
            for _, data in pairs(Globals.Object) do
                if entityDistance <= (data.distance or 2.5) then
                    CreateMenuFromOptions(data.options, hitEntity, entityDistance, 0, data)
                end
            end
        end
    end
end

-- Registration
Citizen.CreateThread(function()
    while GetResourceState('ContextMenu') ~= 'started' do Wait(100) end
    exports['ContextMenu']:Register(OnContextMenu)
end)

-- Player Data Updates
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    PlayerData = QBCore.Functions.GetPlayerData()
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(JobInfo)
    PlayerData.job = JobInfo
end)

RegisterNetEvent('QBCore:Client:OnGangUpdate', function(GangInfo)
    PlayerData.gang = GangInfo
end)

-- Exports
exports('AddTargetEntity', AddTargetEntity)
exports('AddTargetModel', AddTargetModel)
exports('AddTargetBone', AddTargetBone)
exports('AddCircleZone', AddCircleZone)
exports('AddBoxZone', AddBoxZone)
exports('AddPolyZone', AddPolyZone)
exports('AddComboZone', AddComboZone)
exports('AddEntityZone', AddEntityZone)
exports('RemoveTargetBone', RemoveTargetBone)
exports('RemoveTargetEntity', RemoveTargetEntity)
exports('RemoveTargetModel', RemoveTargetModel)
exports('RemoveZone', RemoveZone)
exports('AddGlobalObject', AddGlobalObject)
exports('AddGlobalPed', AddGlobalPed)
exports('AddGlobalVehicle', AddGlobalVehicle)
exports('AddGlobalPlayer', AddGlobalPlayer)
