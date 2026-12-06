local isOpen, cursorActive, nuiReady = false, false, false
local settings = {}

local function clamp(v, a, b) return math.max(a, math.min(b, v)) end

local function loadSettings()
    local raw = GetResourceKvpString('prime_scoreboard_settings')
    local s = raw and json.decode(raw) or {}
    local d = Config.Default
    settings = {
        color    = s.color or d.color,
        mode     = s.mode or d.mode,
        scale    = clamp(tonumber(s.scale) or d.scale, 60, 150),
        opacity  = clamp(tonumber(s.opacity) or d.opacity, 20, 100),
        position = s.position or d.position,
        x = s.x, y = s.y,
    }
end

local function saveSettings()
    SetResourceKvp('prime_scoreboard_settings', json.encode(settings))
end

local function keyName(cmd)
    return GetControlInstructionalButton(0, joaat(cmd) | 0x80000000, true)
end

local function sendInit()
    local jobs, robs = {}, {}
    for _, j in ipairs(Config.Jobs) do jobs[#jobs + 1] = { id = j.id, label = j.label, icon = j.icon } end
    for _, r in ipairs(Config.Robberies) do robs[#robs + 1] = { id = r.id, label = r.label, icon = r.icon, minPolice = r.minPolice } end
    SendNUIMessage({
        action = 'init',
        settings = settings,
        defaults = Config.Default,
        serverName = Config.ServerName,
        subtitle = Config.Subtitle,
        jobs = jobs,
        robberies = robs,
        myId = GetPlayerServerId(PlayerId()),
        key = keyName('+primescoreboard'),
        cursorKey = keyName('primescoreboard_cursor'),
    })
end

local function setCursor(state)
    cursorActive = state
    SetNuiFocus(state, state)
    SendNUIMessage({ action = 'cursor', state = state })
end

local function openBoard()
    if isOpen then return end
    isOpen = true
    sendInit() -- refresh key names in case the player rebinds
    TriggerServerEvent('prime-scoreboard:request')
    SendNUIMessage({ action = 'show' })
    CreateThread(function()
        while isOpen do
            Wait(Config.RefreshInterval)
            if isOpen then TriggerServerEvent('prime-scoreboard:request') end
        end
    end)
end

local function closeBoard()
    if not isOpen then return end
    if cursorActive then setCursor(false) end
    isOpen = false
    SendNUIMessage({ action = 'hide' })
end

RegisterNetEvent('prime-scoreboard:update', function(data)
    SendNUIMessage({ action = 'update', data = data })
end)

-- Open key (+ pressed / - released) -> toggle & hold modes
RegisterCommand('+primescoreboard', function()
    if cursorActive then return end
    if settings.mode == 'hold' then
        openBoard()
    else
        if isOpen then closeBoard() else openBoard() end
    end
end, false)

RegisterCommand('-primescoreboard', function()
    if settings.mode == 'hold' and not cursorActive then closeBoard() end
end, false)

RegisterKeyMapping('+primescoreboard', 'Open Prime Scoreboard', 'keyboard', Config.DefaultKey)

-- Mouse cursor key (only while the scoreboard is open)
RegisterCommand('primescoreboard_cursor', function()
    if isOpen and not cursorActive then setCursor(true) end
end, false)

RegisterKeyMapping('primescoreboard_cursor', 'Prime Scoreboard - Mouse', 'keyboard', Config.CursorKey)

-- NUI callbacks
RegisterNUICallback('ready', function(_, cb)
    nuiReady = true
    sendInit()
    cb('ok')
end)

RegisterNUICallback('saveSettings', function(data, cb)
    settings.color    = data.color or settings.color
    settings.mode     = (data.mode == 'hold') and 'hold' or 'toggle'
    settings.scale    = clamp(tonumber(data.scale) or 100, 60, 150)
    settings.opacity  = clamp(tonumber(data.opacity) or 70, 20, 100)
    settings.position = data.position or settings.position
    settings.x, settings.y = tonumber(data.x), tonumber(data.y)
    saveSettings()
    cb('ok')
end)

-- ESC / mouse button pressed again -> hide cursor
RegisterNUICallback('releaseCursor', function(_, cb)
    setCursor(false)
    -- hold mode: key is not held anymore, so close
    if settings.mode == 'hold' then closeBoard() end
    cb('ok')
end)

RegisterNUICallback('closeBoard', function(_, cb)
    closeBoard()
    cb('ok')
end)

CreateThread(function()
    loadSettings()
    while not nuiReady do Wait(500) end
    sendInit()
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and cursorActive then SetNuiFocus(false, false) end
end)
