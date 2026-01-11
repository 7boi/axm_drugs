local QBCore = exports['qb-core']:GetCoreObject()

RegisterNetEvent('drugs:server:removeItem')
AddEventHandler('drugs:server:removeItem', function(itemName, quantity)
    local src = source
    if not src or src <= 0 then return end

    local hasItem = exports["tgiann-inventory"]:HasItem(src, itemName, quantity)
    if hasItem then
        exports["tgiann-inventory"]:RemoveItem(src, itemName, quantity)
    else
        TriggerClientEvent('QBCore:Notify', src, 'Non hai abbastanza ' .. itemName, 'error')
    end
end)

RegisterNetEvent('drugs:server:addItem')
AddEventHandler('drugs:server:addItem', function(itemName, quantity)
    local src = source
    if not src or src <= 0 then return end

    local canCarry = exports["tgiann-inventory"]:CanCarryItem(src, itemName, quantity)
    if canCarry then
        exports["tgiann-inventory"]:AddItem(src, itemName, quantity)
    else
        TriggerClientEvent('QBCore:Notify', src, 'Non hai abbastanza spazio nell\'inventario', 'error')

        local playerPed = GetPlayerPed(src)
        local coords = GetEntityCoords(playerPed)
        exports["tgiann-inventory"]:CustomDrop('drug_overflow_' .. math.random(1000, 9999), {
            {name = itemName, amount = quantity}
        }, vector3(coords.x, coords.y, coords.z))
        TriggerClientEvent('QBCore:Notify', src, 'L\'oggetto è stato lasciato a terra', 'primary')
    end
end)