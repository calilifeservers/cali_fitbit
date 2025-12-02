local QBCore = exports['qb-core']:GetCoreObject()

local isLoggedIn = false


local function openWatch()
	SendNUIMessage({
        action = "openWatch",
        watchData = {},
    })
    SetNuiFocus(true, true)
	playAnim('amb@code_human_wander_idles_fat@male@idle_a','idle_a_wristwatch',2500)
end

function playAnim(animDict, animName, duration)
    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do
        Citizen.Wait(0)
    end
    TaskPlayAnim(GetPlayerPed(-1), animDict, animName, 1.0, -1.0, duration, 49, 1, false, false, false)
    RemoveAnimDict(animDict)
end

local function closeWatch()
    SetNuiFocus(false, false)
end

-- Events

RegisterNetEvent('QBCore:Client:OnPlayerLoaded')
AddEventHandler('QBCore:Client:OnPlayerLoaded', function()
    TriggerServerEvent('qb-fitbit:server:setValue', 'reset', 0)
	isLoggedIn = true
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload')
AddEventHandler('QBCore:Client:OnPlayerUnload', function()
	isLoggedIn = false
end)

RegisterNetEvent('qb-fitbit:use', function()
	openWatch()
end)

-- NUI Callbacks

RegisterNUICallback('close', function(_, cb)
    closeWatch()
    cb('ok')
end)

RegisterNUICallback('setFoodWarning', function(data, cb)
    local foodValue = tonumber(data.value)
    TriggerServerEvent('qb-fitbit:server:setValue', 'food', foodValue)
    QBCore.Functions.Notify('Fitbit: Food reminder set at '..foodValue..'%', 'saved')
    cb('ok')
end)

RegisterNUICallback('setThirstWarning', function(data, cb)
    local thirstValue = tonumber(data.value)
    TriggerServerEvent('qb-fitbit:server:setValue', 'thirst', thirstValue)
    QBCore.Functions.Notify('Fitbit: Drink reminder set at '..thirstValue..'%', 'saved')
    cb('ok')
end)

CreateThread(function()
	local FirstFoodWarning, LastFoodWarning, FirstDrinkWarning, LastDrinkWarning = false, false, false, false
    
	while true do
		if isLoggedIn then	
			if Config.Framework == "qbcore" then
				local playerData = QBCore.Functions.GetPlayerData()
				local dead = playerData.metadata["isdead"]
				local hunger = playerData.metadata["hunger"]
				local thirst = playerData.metadata["thirst"]
				local foodReminder = playerData.metadata["fitbit"].food
				local drinkReminder = playerData.metadata["fitbit"].thirst
				QBCore.Functions.TriggerCallback('qb-fitbit:server:HasFitbit', function(hasItem)
					if hasItem then	
						if Config.Debug then print('has item') end
						if foodReminder > 0 then
							if Config.Debug then print ('foodReminder is set') print (foodReminder) end
							if hunger < foodReminder then
								QBCore.Functions.Notify('FITBIT: You are getting hungry! '..playerData.metadata['hunger']..'%', 'info')
								PlaySound(-1, "Event_Start_Text", "GTAO_FM_Events_Soundset", 0, 0, 1)
							end
						else	
							if Config.Debug then print ('foodReminder is not set') end
							if not FirstFoodWarning then
								if hunger < Config.Hunger then
									QBCore.Functions.Notify(Config.Lang.firstfoodwarning, 'info')
									PlaySound(-1, "Event_Start_Text", "GTAO_FM_Events_Soundset", 0, 0, 1)
									FirstFoodWarning = true
								else
								FirstFoodWarning = false
								end
							elseif not LastFoodWarning then
								if hunger < Config.Hunger then
									QBCore.Functions.Notify(Config.Lang.lastfoodwarning, 'info')
									PlaySound(-1, "Event_Start_Text", "GTAO_FM_Events_Soundset", 0, 0, 1)
									LastFoodWarning = true
								else
								LastFoodWarning = false
								end
							end
						end
						if drinkReminder > 0 then
							if Config.Debug then print ('drinkReminder is set') print (drinkReminder) end
							if thirst < drinkReminder then
								QBCore.Functions.Notify('FITBIT: You are getting thirsty! '..playerData.metadata['thirst']..'%', 'info')
								PlaySound(-1, "Event_Start_Text", "GTAO_FM_Events_Soundset", 0, 0, 1)
							end
						else
							if Config.Debug then print ('drinkReminder is not set') end
							if not FirstDrinkWarning then
								if thirst < Config.Thirst then
									QBCore.Functions.Notify(Config.Lang.firstdrinkwarning, 'info')
									PlaySound(-1, "Event_Start_Text", "GTAO_FM_Events_Soundset", 0, 0, 1)
									FirstDrinkWarning = true
								else
								FirstDrinkWarning = false
								end
							elseif not LastDrinkWarning then
								if thirst < Config.Thirst then
									QBCore.Functions.Notify(Config.Lang.lastdrinkwarning, 'info')
									PlaySound(-1, "Event_Start_Text", "GTAO_FM_Events_Soundset", 0, 0, 1)
									LastDrinkWarning = true
								else
								LastDrinkWarning = false
								end
							end
						end
					else
						if Config.Debug then print ('no item') end
						if not FirstFoodWarning then	
							if Config.Debug then print ('first food warning') print (FirstFoodWarning) print (hunger) end
							if hunger < Config.Hunger then
								QBCore.Functions.Notify(Config.Lang.firstfitbitfoodwarning, 'info')
								PlaySound(-1, "Event_Start_Text", "GTAO_FM_Events_Soundset", 0, 0, 1)
								FirstFoodWarning = true
							else
							FirstFoodWarning = false
							end
						elseif not LastFoodWarning then
							if Config.Debug then print ('last food warning') print (LastFoodWarning) print (hunger) end
							if hunger < Config.Hunger then
								QBCore.Functions.Notify(Config.Lang.lastfoodwarning, 'info')
								PlaySound(-1, "Event_Start_Text", "GTAO_FM_Events_Soundset", 0, 0, 1)
								LastFoodWarning = true
							else
							LastFoodWarning = false
							end
						end
						if not FirstDrinkWarning then
							if Config.Debug then print ('first drink warning ') print (FirstDrinkWarning) print (thirst) end
							if thirst < Config.Thirst then
								QBCore.Functions.Notify(Config.Lang.firstfitbitdrinkwarning, 'info')
								PlaySound(-1, "Event_Start_Text", "GTAO_FM_Events_Soundset", 0, 0, 1)
								FirstDrinkWarning = true
							else
							FirstDrinkWarning = false
							end
						elseif not LastDrinkWarning then
							print ('last drink warning ') print (LastDrinkWarning) print (thirst)
							if thirst < Config.Thirst then
								QBCore.Functions.Notify(Config.Lang.lastdrinkwarning, 'info')
								PlaySound(-1, "Event_Start_Text", "GTAO_FM_Events_Soundset", 0, 0, 1)
								LastDrinkWarning = true
							else
							LastDrinkWarning = false
							end
						end
					end
				end, "fitbit")
			end
		end
	Wait(Config.TimeBetweenChecking * 1000)
	end
end)