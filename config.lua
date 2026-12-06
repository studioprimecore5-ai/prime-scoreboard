Config = {}

-- PrimeCore Studio banner in the server / txAdmin console on start
Config.ConsoleBanner = true

-- Check for new Prime Scoreboard versions on start (shown in the console)
Config.VersionCheck = true

-- 'auto' | 'qbx' (Qbox) | 'qb' | 'esx' | 'standalone'
Config.Framework = 'auto'

Config.ServerName = 'PRIME SCOREBOARD'
Config.Subtitle   = 'Live Server Status'

-- Default open key (players can rebind: ESC > Settings > Key Bindings > FiveM)
Config.DefaultKey = 'HOME'

-- Mouse cursor key: while the scoreboard is open, press this to unlock the mouse
-- (to click the settings icon / drag the scoreboard to a new position)
-- Players can rebind: ESC > Settings > Key Bindings > FiveM > "Prime Scoreboard - Mouse"
Config.CursorKey = 'INSERT'

-- Default values for every player (each player can change & they are saved locally)
Config.Default = {
    color    = '#38bdf8',   -- sky blue
    mode     = 'toggle',    -- 'toggle' = press once to open/close | 'hold' = open only while holding
    scale    = 100,         -- size % (60 - 150)
    opacity  = 70,          -- glass opacity % (20 - 100)
    position = 'top-right'  -- top-left, top-center, top-right, center-left, center, center-right,
                            -- bottom-left, bottom-center, bottom-right, custom
}

-- Count only on-duty players? (QBCore / Qbox onduty)
Config.OnlyOnDuty = true

-- How often (ms) the server refreshes the counts
Config.RefreshInterval = 3000

-- Jobs to show. 'jobs' = job names in your framework that count toward this entry
Config.Jobs = {
    { id = 'police',     label = 'Police',      icon = 'fa-solid fa-shield-halved', jobs = { 'police', 'sheriff', 'lspd', 'bcso' } },
    { id = 'ems',        label = 'EMS',         icon = 'fa-solid fa-truck-medical', jobs = { 'ambulance', 'ems', 'doctor' } },
    { id = 'burgershot', label = 'Burger Shot', icon = 'fa-solid fa-burger',        jobs = { 'burgershot' } },
    { id = 'uwucafe',    label = 'UwU Cafe',    icon = 'fa-solid fa-mug-hot',       jobs = { 'uwucafe', 'catcafe' } },
    { id = 'sushicafe',  label = 'Sushi Cafe',  icon = 'fa-solid fa-fish',          jobs = { 'sushi', 'sushicafe', 'sushibar' } },
}

-- Which Config.Jobs id is used as the "police" count for robbery unlocks
Config.PoliceJobId = 'police'

-- Robberies: unlocked when online police >= minPolice
-- (You can also force lock/unlock from other scripts - see README)
Config.Robberies = {
    { id = 'store',     label = 'Store Robbery',     icon = 'fa-solid fa-store',          minPolice = 2 },
    { id = 'atm',       label = 'ATM Robbery',       icon = 'fa-solid fa-money-bill',     minPolice = 2 },
    { id = 'house',     label = 'House Robbery',     icon = 'fa-solid fa-house',          minPolice = 2 },
    { id = 'jewelry',   label = 'Jewelry Store',     icon = 'fa-solid fa-gem',            minPolice = 4 },
    { id = 'fleeca',    label = 'Fleeca Bank',       icon = 'fa-solid fa-building-columns', minPolice = 4 },
    { id = 'paleto',    label = 'Paleto Bank',       icon = 'fa-solid fa-vault',          minPolice = 5 },
    { id = 'pacific',   label = 'Pacific Bank',      icon = 'fa-solid fa-landmark',       minPolice = 6 },
}
