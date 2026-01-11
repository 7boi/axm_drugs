local QBCore = exports['qb-core']:GetCoreObject()
local isCollecting = false
local isProcessing = false
local currentDrug = nil

-- cache
local loadedTextures = {}

local function LoadMarkerTexture(drug)
    local markerConfig = Config.Locations[drug].marker
    if not markerConfig or not markerConfig.textureDict or not markerConfig.textureName then 
        return false 
    end
    
    local textureDict = markerConfig.textureDict

    if loadedTextures[textureDict] then 
        return true 
    end

    RequestStreamedTextureDict(textureDict)
    local timeout = 0
    while not HasStreamedTextureDictLoaded(textureDict) and timeout < 5000 do
        Wait(50)
        timeout = timeout + 50
    end
    
    if HasStreamedTextureDictLoaded(textureDict) then
        loadedTextures[textureDict] = true
        print("^2[DRUGS] Texture caricata: " .. textureDict .. "^7")
        return true
    else
        print("^1[DRUGS] Impossibile caricare texture: " .. textureDict .. "^7")
        return false
    end
end

local function DrawAnimatedMarker(coords, drug)
    local markerConfig = Config.Locations[drug].marker
    if not markerConfig then return end
    
    local time = GetGameTimer() * 0.001
    local newZ = coords.z + math.sin(time * 0.8) * 0.06

    DrawMarker(
        Config.MarkerSettings.type,
        coords.x, coords.y, newZ,
        320.0, -320.0, 0.0, 90.0, 0.0, 0.0,
        markerConfig.size.x, markerConfig.size.y, markerConfig.size.z,
        markerConfig.color.r, markerConfig.color.g, markerConfig.color.b, markerConfig.color.a,
        false, true, 2, false,
        markerConfig.textureDict,
        markerConfig.textureName,
        false
    )
end

local function DrawText3D(coords, text)
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(true)
    AddTextComponentString(text)
    SetDrawOrigin(coords.x, coords.y, coords.z + 0.5, 0)
    DrawText(0.0, 0.0)

    local factor = (string.len(text)) / 370
    DrawRect(0.0, 0.0125, 0.017 + factor, 0.03, 0, 0, 0, 75)
    ClearDrawOrigin()
end

function startCollection(drug)
    if isCollecting or isProcessing then
        exports.lation_ui:cancelProgress()
        Citizen.Wait(500)
    end
    
    if drug == 'speedball' then
        QBCore.Functions.Notify('Non puoi raccogliere speedball.', 'error')
        return
    end

    local playerPed = PlayerPedId()
    local playerPos = GetEntityCoords(playerPed)
    local collectLocation = Config.Locations[drug].collect

    if #(playerPos - collectLocation) < Config.MarkerSettings.interactionDistance then
        if not isCollecting then
            isCollecting = true
            QBCore.Functions.Notify('Raccogliendo ' .. Config.Items[drug].label, 'primary')

            local success = exports.lation_ui:progressBar({
                label = 'Raccolta in corso',
                description = 'Raccogliendo ' .. Config.Items[drug].label .. '...',
                duration = Config.ProcessingTimes[drug] * 1000,
                icon = 'fas fa-seedling',
                iconColor = '#10B981',
                color = '#10B981',
                useWhileDead = false,
                canCancel = true,
                disable = {
                    move = true,
                    car = true,
                    combat = true
                },
                anim = {
                    dict = "amb@world_human_gardener_plant@male@base",
                    clip = "base"
                }
            })

            if success then
                local quantity = math.random(Config.ItemQuantities[drug].collect.min, Config.ItemQuantities[drug].collect.max)
                TriggerServerEvent('drugs:server:addItem', drug, quantity)
                QBCore.Functions.Notify('Hai raccolto ' .. quantity .. ' unità di ' .. Config.Items[drug].label, 'success')
            else
                QBCore.Functions.Notify('Raccolta interrotta', 'error')
            end
            
            isCollecting = false
        else
            QBCore.Functions.Notify('Stai già raccogliendo!', 'error')
        end
    else
        QBCore.Functions.Notify('Non sei vicino a una zona di raccolta', 'error')
    end
end

function startProcessing(drug)
    if isCollecting or isProcessing then
        exports.lation_ui:cancelProgress()
        Citizen.Wait(500)
    end

    local playerPed = PlayerPedId()
    local playerPos = GetEntityCoords(playerPed)
    local processLocation = Config.Locations[drug].process

    if #(playerPos - processLocation) < Config.MarkerSettings.interactionDistance then
        if drug == 'speedball' then
            local mdmaCount = exports["tgiann-inventory"]:GetItemCount('mdma_processata')
            local cocainaCount = exports["tgiann-inventory"]:GetItemCount('cocaina_processata')
            processDrug({ mdma_processata = mdmaCount, cocaina_processata = cocainaCount }, drug)
        else
            local itemCount = exports["tgiann-inventory"]:GetItemCount(drug)
            processDrug({ [drug] = itemCount }, drug)
        end
    else
        QBCore.Functions.Notify('Non sei vicino a una zona di processo', 'error')
    end
end

function processDrug(quantity, drug)
    local playerPed = PlayerPedId()

    if drug == 'speedball' then
        local mdmaQuantity = quantity['mdma_processata'] or 0
        local cocainaQuantity = quantity['cocaina_processata'] or 0
        local requiredMDMA = Config.ItemQuantities['speedball'].process.mdma
        local requiredCocaina = Config.ItemQuantities['speedball'].process.cocaina_processata

        if mdmaQuantity >= requiredMDMA and cocainaQuantity >= requiredCocaina then
            if not isProcessing then
                isProcessing = true
                QBCore.Functions.Notify('Preparando speedball...', 'primary')

                local success = exports.lation_ui:progressBar({
                    label = 'Preparazione Speedball',
                    description = 'Mescolando MDMA e cocaina processata...',
                    duration = Config.ProcessingTimes['speedball'] * 1000,
                    icon = 'fas fa-flask',
                    iconColor = '#F59E0B',
                    color = '#F59E0B',
                    useWhileDead = false,
                    canCancel = true,
                    disable = {
                        move = true,
                        car = true,
                        combat = true
                    },
                    anim = {
                        dict = "mini@repair",
                        clip = "fixing_a_ped"
                    }
                })

                if success then
                    TriggerServerEvent('drugs:server:removeItem', 'mdma_processata', requiredMDMA)
                    TriggerServerEvent('drugs:server:removeItem', 'cocaina_processata', requiredCocaina)
                    TriggerServerEvent('drugs:server:addItem', 'speedball', 1)
                    QBCore.Functions.Notify('Hai preparato 1 unità di speedball.', 'success')
                else
                    QBCore.Functions.Notify('Processo interrotto', 'error')
                end
                
                isProcessing = false
            else
                QBCore.Functions.Notify('Stai già elaborando!', 'error')
            end
        else
            QBCore.Functions.Notify('Non hai abbastanza MDMA o cocaina processata per preparare speedball', 'error')
        end
    else
        if quantity[drug] >= Config.ItemQuantities[drug].process then
            if not isProcessing then
                isProcessing = true
                QBCore.Functions.Notify('Processando ' .. Config.Items[drug].label, 'primary')

                local success = exports.lation_ui:progressBar({
                    label = 'Processamento in corso',
                    description = 'Lavorando ' .. Config.Items[drug].label .. '...',
                    duration = Config.ProcessingTimes[drug] * 1000,
                    icon = 'fas fa-cog',
                    iconColor = '#6366F1',
                    color = '#6366F1',
                    iconAnimation = 'spin',
                    useWhileDead = false,
                    canCancel = true,
                    disable = {
                        move = true,
                        car = true,
                        combat = true
                    },
                    anim = {
                        dict = "mini@repair",
                        clip = "fixing_a_ped"
                    }
                })

                if success then
                    TriggerServerEvent('drugs:server:removeItem', drug, Config.ItemQuantities[drug].process)
                    TriggerServerEvent('drugs:server:addItem', drug .. '_processata', 1)
                    QBCore.Functions.Notify('Hai elaborato 1 unità di ' .. Config.Items[drug].label, 'success')
                else
                    QBCore.Functions.Notify('Processo interrotto', 'error')
                end
                
                isProcessing = false
            else
                QBCore.Functions.Notify('Stai già elaborando!', 'error')
            end
        else
            QBCore.Functions.Notify('Non hai abbastanza ' .. Config.Items[drug].label .. ' per elaborare', 'error')
        end
    end
end

CreateThread(function()
    for drug, locations in pairs(Config.Locations) do
        if locations.marker then
            LoadMarkerTexture(drug)
        end
    end

    while true do
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local isNearAnyLocation = false

        for drug, locations in pairs(Config.Locations) do
            if locations.collect then
                local collectDist = #(playerCoords - locations.collect)
                if collectDist < Config.MarkerSettings.drawDistance then
                    isNearAnyLocation = true
                    
                    DrawAnimatedMarker(locations.collect, drug)
                    
                    if collectDist < Config.MarkerSettings.interactionDistance then
                        DrawText3D(locations.collect, "[E] Raccogliere " .. Config.Items[drug].label)
                        
                        if IsControlJustReleased(0, 38) then
                            startCollection(drug)
                        end
                    end
                end
            end

            if locations.process then
                local processDist = #(playerCoords - locations.process)
                if processDist < Config.MarkerSettings.drawDistance then
                    isNearAnyLocation = true
                    
                    DrawAnimatedMarker(locations.process, drug)
                    
                    if processDist < Config.MarkerSettings.interactionDistance then
                        DrawText3D(locations.process, "[E] Processare " .. Config.Items[drug].label)
                        
                        if IsControlJustReleased(0, 38) then
                            startProcessing(drug)
                        end
                    end
                end
            end
        end
        
        Wait(isNearAnyLocation and 0 or 1000)
    end
end)

RegisterCommand('resetprogress', function()
    exports.lation_ui:cancelProgress()
    isCollecting = false
    isProcessing = false
end, false)

AddEventHandler('onResourceStop', function(resourceName)
    if (GetCurrentResourceName() ~= resourceName) then return end
    exports.lation_ui:cancelProgress()
    isCollecting = false
    isProcessing = false
end)

AddEventHandler('playerDropped', function()
    exports.lation_ui:cancelProgress()
    isCollecting = false
    isProcessing = false
end)

AddEventHandler('onPlayerDeath', function()
    if exports.lation_ui:progressActive() then
        exports.lation_ui:cancelProgress()
        isCollecting = false
        isProcessing = false
    end
end)