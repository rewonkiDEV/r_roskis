local Framework
if Config.framework == 'esx' then
    Framework = exports['es_extended']:getSharedObject()
elseif Config.framework == 'qbcore' then
    Framework = exports['qb-core']:GetCoreObject()
end

-- Load locale on client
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
local targetName = 'rewonki_trash_target'

for _, model in pairs(Config.TrashModels) do
    if Config.framework == 'esx' then
        exports.ox_target:addModel(model, {
            label = Lang.SEARCH_BIN or 'Search bin',
            icon = 'fas fa-trash',
            distance = 1.5,
            onSelect = function(data)
                local coords = GetEntityCoords(data.entity)
                local binId = string.format("%d_%d_%d", math.floor(coords.x), math.floor(coords.y), math.floor(coords.z))

                TaskStartScenarioInPlace(PlayerPedId(), 'PROP_HUMAN_BUM_BIN', 0, true)
                lib.progressCircle({
                    duration = 2000,
                    label = Lang.PROGRESS_SEARCH or 'Searching...',
                    position = 'bottom',
                    useWhileDead = false,
                    canCancel = true,
                })
                ClearPedTasks(PlayerPedId())

                TriggerServerEvent('rewonki:attemptLoot', binId)
            end
        })

    elseif Config.framework == 'qbcore' then
        exports['qb-target']:AddTargetModel(model, {
            options = {
                {
                    label = Lang.SEARCH_BIN or 'Search bin',
                    icon = 'fas fa-trash',
                    action = function(entity)
                        local coords = GetEntityCoords(entity)
                        local binId = string.format("%d_%d_%d", math.floor(coords.x), math.floor(coords.y), math.floor(coords.z))

                        TaskStartScenarioInPlace(PlayerPedId(), 'PROP_HUMAN_BUM_BIN', 0, true)

                        QBCore.Functions.Progressbar("search_dustbin", Lang.PROGRESS_SEARCH or 'Searching...', 5000, false, true, {
                            disableMovement = true,
                            disableCarMovement = true,
                            disableMouse = false,
                            disableCombat = true,
                        }, {}, {}, {}, function()
                            ClearPedTasks(PlayerPedId())
                            TriggerServerEvent('rewonki:attemptLoot', binId)
                        end, function()
                            ClearPedTasks(PlayerPedId())
                            local stopMsg = Lang.STOPPED_SEARCHING or 'You stopped searching'
                            if GetResourceState('okokNotify') == 'started' then
                                TriggerEvent('okokNotify:Alert', Lang.ADD_LOOT_TITLE or 'Dustbin', stopMsg, Config.NotifyDuration or 5000, 'error')
                            else
                                QBCore.Functions.Notify(stopMsg, 'error', 5000)
                            end
                        end)
                    end,
                }
            },
            distance = 1.0,
        })
    end
end

exports.ox_target:addModel(Config.DumpsterModels, {
    name = targetName,
    label = Lang.DROP_TRASH or 'Throw trash',
    event = "rewonki:openTrashInventory",
    icon = 'fa-solid fa-trash-can',
    distance = 2.0,
    onSelect = function(data)
        local binEntity = data.entity
        local coords = GetEntityCoords(binEntity)
        coords = vector3(math.floor(coords.x), math.floor(coords.y), math.floor(coords.z))
        local stashName = "trash_" .. tostring(binEntity)

        TriggerServerEvent('rewonki:openStashServer', stashName, coords)
    end
})

RegisterNetEvent('rewonki:openStashClient', function(stash)
    if exports.ox_inventory:openInventory('stash', stash) == false then
        TriggerServerEvent('rewonki:lazyRegisterStash', stash)
    end
end)