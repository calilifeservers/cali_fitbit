local QBCore = exports['qb-core']:GetCoreObject()
local item = 'fitbit'

QBCore.Functions.CreateUseableItem('fitbit', function(source, item)
    local Player = QBCore.Functions.GetPlayer(source)
	local itemData = Player.Functions.GetItemBySlot(item.slot)
	if Player.Functions.GetItemBySlot(item.slot) ~= nil then
	TriggerClientEvent('qb-fitbit:use', source)
	end
end)

RegisterNetEvent('qb-fitbit:server:setValue', function(type, value)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
	local fitbitData = {}
    if not Player then return end
	
	if type == 'thirst' then
		local currentMeta = Player.PlayerData.metadata['fitbit']
		fitbitData = {
			thirst = value or currentMeta.thirst,
			food = currentMeta.food,
		}
		
	elseif type == 'food' then
		local currentMeta = Player.PlayerData.metadata['fitbit']
		fitbitData = {
			food = value or currentMeta.food,
			thirst = currentMeta.thirst,
		}
	elseif type == 'reset' then
		local currentMeta = Player.PlayerData.metadata['fitbit']
		fitbitData = {
			food = value,
			thirst = value,
		}
	end
    Player.Functions.SetMetaData('fitbit', fitbitData)
end)

QBCore.Functions.CreateCallback('qb-fitbit:server:HasFitbit', function(source, cb)
    local Ply = QBCore.Functions.GetPlayer(source)
    local Fitbit = Ply.Functions.GetItemByName("fitbit")

    if Fitbit ~= nil then
        cb(true)
    else
        cb(false)
    end
end)