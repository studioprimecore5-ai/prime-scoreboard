local QBCore, ESX
local framework = Config.Framework

CreateThread(function()
    if framework == 'auto' then
        -- check Qbox first: qbx_core also provides 'qb-core' for compatibility
        if GetResourceState('qbx_core') == 'started' then framework = 'qbx'
        elseif GetResourceState('qb-core') == 'started' then framework = 'qb'
        elseif GetResourceState('es_extended') == 'started' then framework = 'esx'
        else framework = 'standalone' end
    end
    if framework == 'qbx' then
        -- Qbox has no core object; players are read via exports.qbx_core
    elseif framework == 'qb' then
        QBCore = exports['qb-core']:GetCoreObject()
    elseif framework == 'esx' then
        ESX = exports['es_extended']:getSharedObject()
    end
    print(('[prime-scoreboard] framework: %s'):format(framework))
end)

-- job name -> Config.Jobs id lookup
local jobLookup = {}
for _, j in ipairs(Config.Jobs) do
    for _, name in ipairs(j.jobs) do jobLookup[name] = j.id end
end

-- manual overrides from other scripts: robberyId -> true(unlocked)/false(locked)/nil(auto)
local overrides = {}
local cache = { players = 0, maxPlayers = GetConvarInt('sv_maxclients', 48), jobs = {}, robberies = {} }

local function countJobs()
    local counts = {}
    for _, j in ipairs(Config.Jobs) do counts[j.id] = 0 end

    if framework == 'qbx' then
        for _, Player in pairs(exports.qbx_core:GetQBPlayers()) do
            local job = Player.PlayerData and Player.PlayerData.job
            local id = job and jobLookup[job.name]
            if id and (not Config.OnlyOnDuty or job.onduty) then
                counts[id] = counts[id] + 1
            end
        end
    elseif framework == 'qb' and QBCore then
        for _, Player in pairs(QBCore.Functions.GetQBPlayers()) do
            local job = Player.PlayerData.job
            local id = job and jobLookup[job.name]
            if id and (not Config.OnlyOnDuty or job.onduty) then
                counts[id] = counts[id] + 1
            end
        end
    elseif framework == 'esx' and ESX then
        for _, xPlayer in pairs(ESX.GetExtendedPlayers()) do
            local job = xPlayer.getJob and xPlayer.getJob() or xPlayer.job
            local id = job and jobLookup[job.name]
            if id and (not Config.OnlyOnDuty or job.onDuty ~= false) then
                counts[id] = counts[id] + 1
            end
        end
    end
    return counts
end

local function refresh()
    local jobs = countJobs()
    local police = jobs[Config.PoliceJobId] or 0
    local robs = {}
    for _, r in ipairs(Config.Robberies) do
        local unlocked = police >= r.minPolice
        if overrides[r.id] ~= nil then unlocked = overrides[r.id] end
        robs[#robs + 1] = { id = r.id, unlocked = unlocked, minPolice = r.minPolice }
    end
    cache.players = #GetPlayers()
    cache.jobs = jobs
    cache.robberies = robs
end

CreateThread(function()
    Wait(1000)
    while true do
        refresh()
        Wait(Config.RefreshInterval)
    end
end)

local lastReq = {}
RegisterNetEvent('prime-scoreboard:request', function()
    local src = source
    local now = GetGameTimer()
    if lastReq[src] and now - lastReq[src] < 800 then return end
    lastReq[src] = now
    TriggerClientEvent('prime-scoreboard:update', src, cache)
end)

AddEventHandler('playerDropped', function() lastReq[source] = nil end)

-- Exports for other robbery scripts
-- exports['prime-scoreboard']:SetRobberyState('fleeca', false)  -> force locked (eg: cooldown)
-- exports['prime-scoreboard']:SetRobberyState('fleeca', nil)    -> back to automatic
exports('SetRobberyState', function(id, state)
    overrides[id] = state
    refresh()
end)

exports('GetJobCount', function(id)
    return cache.jobs[id] or 0
end)
