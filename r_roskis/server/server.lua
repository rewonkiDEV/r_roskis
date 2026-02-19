local lootedBins = {}

if Config.framework == 'esx' then
    ESX = exports['es_extended']:getSharedObject()
elseif Config.framework == 'qb' then
    QBCore = exports['qb-core']:GetCoreObject()
end

-- Load locale file from `Config.LocaleFolder`/`Config.Locale`.lua
local function LoadLocale()
    local folder = Config.LocaleFolder or 'locales'
    local locale = Config.Locale or 'en'
    local path = folder .. '/' .. locale .. '.lua'
    local content = LoadResourceFile(GetCurrentResourceName(), path)
    if not content then return {} end
    local ok, chunk = pcall(load, content)
    if not ok or type(chunk) ~= 'function' then return {} end
    local ok2, tbl = pcall(chunk)
    if not ok2 or type(tbl) ~= 'table' then return {} end
    return tbl
end

local Lang = LoadLocale()

local function getPlayer(source)
    if Config.framework == 'esx' then
        return ESX.GetPlayerFromId(source)
    else
        return QBCore.Functions.GetPlayer(source)
    end
end

local function addLootToPlayer(player, item, amount)
    local src = player.source
    if GetResourceState('ox_inventory') == 'started' then
        exports.ox_inventory:AddItem(player.source, item, amount)
        TriggerClientEvent('inventory:client:ItemBox', player.source, item, 'add')
    else
        if Config.framework == 'esx' then
            player.addInventoryItem(item, amount)
        else
            player.Functions.AddItem(item, amount)
            TriggerClientEvent('inventory:client:ItemBox', player.source, QBCore.Shared.Items[item], 'add')
        end
    end
    local title = Lang.ADD_LOOT_TITLE or 'Dustbin'
    local description = (Lang.ADD_LOOT_DESC and string.format(Lang.ADD_LOOT_DESC, amount, item)) or ('You get some ' .. amount .. 'x ' .. item .. ' from the dustbin.')
    local duration = Config.NotifyDuration or 5000
    if GetResourceState('okokNotify') == 'started' then
        TriggerClientEvent('okokNotify:Alert', src, title, description, duration, 'success')
    elseif GetResourceState('ox_lib') == 'started' then
        TriggerClientEvent('ox_lib:notify', src, {
            title = title,
            description = description,
            type = 'success'
        })
    else
        if Config.framework == 'esx' then
            TriggerClientEvent('esx:showNotification', src, description)
        else
            TriggerClientEvent('QBCore:Notify', src, description, 'success')
        end
    end
end

RegisterServerEvent('rewonki:attemptLoot', function(binId)
     local src = source
     local player = getPlayer(src)
     if not player then return end
 
     local currentTime = os.time()
     if lootedBins[binId] and (currentTime - lootedBins[binId]) < Config.Cooldown then
            local title = Lang.DUSTBIN_RECENT_TITLE or 'Dustbin'
            local msg = Lang.DUSTBIN_RECENT_MSG or 'This dustbin was recently searched.'
            local duration = Config.NotifyDuration or 5000
            if GetResourceState('okokNotify') == 'started' then
                TriggerClientEvent('okokNotify:Alert', src, title, msg, duration, 'error')
            elseif GetResourceState('ox_lib') == 'started' then
                TriggerClientEvent('ox_lib:notify', src, { title = title, description = msg, type = 'error' })
            else
                if Config.framework == 'esx' then
                    TriggerClientEvent('esx:showNotification', src, msg)
                else
                    TriggerClientEvent('QBCore:Notify', src, msg, 'error')
                end
            end
         return
     end
 
     lootedBins[binId] = currentTime
 
     local foundItem = false
 
     for _, loot in pairs(Config.LootItems) do
         if math.random(1, 100) <= loot.chance then
             local amount = math.random(loot.min, loot.max)
             addLootToPlayer(player, loot.item, amount)
             foundItem = true
         end
     end
 
     if not foundItem then
         local title = Lang.NOTHING_FOUND_TITLE or 'Dustbin'
         local msg = Lang.NOTHING_FOUND_MSG or 'Nothing was found.'
         local duration = Config.NotifyDuration or 5000
         if GetResourceState('okokNotify') == 'started' then
             TriggerClientEvent('okokNotify:Alert', src, title, msg, duration, 'info')
         elseif GetResourceState('ox_lib') == 'started' then
             TriggerClientEvent('ox_lib:notify', src, { title = title, description = msg, type = 'info' })
         else
             if Config.framework == 'esx' then
                 TriggerClientEvent('esx:showNotification', src, msg)
             else
                 TriggerClientEvent('QBCore:Notify', src, msg, 'error')
             end
         end
     end
 end)

 AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then
        return
    end

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `garbage_bins` (
            `id` INT AUTO_INCREMENT PRIMARY KEY,
            `stash` VARCHAR(100) NOT NULL,
            `xCoord` INT(50) NOT NULL,
            `yCoord` INT(50) NOT NULL,
            `zCoord` INT(50) NOT NULL
        );
    ]], {}, function(affectedRows)
        print("Dumpster database ready")
    end)
end)

-- Update checker: performs a simple HTTP request to Config.UpdateURL and prints status to server console
AddEventHandler('onResourceStart', function(resName)
    if GetCurrentResourceName() ~= resName then return end

    if not Config.CheckForUpdates then
        print("[rewonki] Update checker disabled in config.")
        return
    end

    local updateUrl = Config.UpdateURL or 'https://raw.githubusercontent.com/rewonki/rs_dustbin/main/version.txt'
    local current = Config.Version or '1.0.0'

    PerformHttpRequest(updateUrl, function(statusCode, response, headers)
        if statusCode == 200 and response then
            local latest = tostring(response):gsub('%s+', '')
            if latest ~= current then
                print('^33[rewonki]^0 Update available: ' .. latest .. ' (you have ' .. current .. ')')
            else
                print('^32[rewonki]^0 Script is up to date (' .. current .. ')')
            end
        else
            print('^33[rewonki]^0 Update check failed (HTTP ' .. tostring(statusCode) .. ')')
        end
    end, 'GET', '', { ['Content-Type'] = 'text/plain' })
end)

RegisterNetEvent('rewonki:openStashServer', function(stashName, coords)
    local src = source
    
    MySQL.query('SELECT * FROM garbage_bins WHERE xCoord = ? AND yCoord = ? AND zCoord = ?', 
        {coords.x, coords.y, coords.z}, 
        function(result)
            if #result > 0 then
                local existingStashName = result[1].stash

                TriggerClientEvent('rewonki:openStashClient', src, existingStashName)
            else
                oxRegisterStash(stashName)

                MySQL.query('INSERT INTO garbage_bins (stash, xCoord, yCoord, zCoord) VALUES (?, ?, ?, ?)', {
                    stashName,
                    coords.x,
                    coords.y,
                    coords.z
                })

                TriggerClientEvent('rewonki:openStashClient', src, stashName)
            end  
        end)
end)

RegisterNetEvent('rewonki:lazyRegisterStash', function(stash)
    local src = source

    oxRegisterStash(stash)
    TriggerClientEvent('rewonki:openStashClient', src, stash)
end)
 