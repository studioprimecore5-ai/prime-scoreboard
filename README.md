# Prime Scoreboard (FiveM)

Sky blue glass theme scoreboard for Qbox / QBCore / ESX / Standalone (auto detected).

## Install
1. Put the `prime-scoreboard` folder in your server's `resources` folder.
2. Add `ensure prime-scoreboard` to `server.cfg` (after qbx_core / qb-core / es_extended).
3. Edit the server name, jobs, robberies and police requirements in `config.lua`.

## Player features
- **Open key**: default `HOME`. The scoreboard opens with the settings (gear) and close buttons in the header.
  Change it: ESC > Settings > Key Bindings > FiveM > "Open Prime Scoreboard".
- **Mouse key**: default `INSERT`. While the scoreboard is open, press it to unlock the mouse.
  - Click the **gear icon** to open settings: color (default sky blue), size, glass opacity, position presets
    and open mode (*Press once* = toggle / *Hold key* = shown only while the key is held).
  - Grab the header and **drag** the scoreboard anywhere on the screen (saved automatically).
  - **ESC** locks the mouse again. **X** closes the scoreboard.
  - Change it: ESC > Settings > Key Bindings > FiveM > "Prime Scoreboard - Mouse".
- Settings are saved locally on each player's PC.

## Robbery unlock
A robbery shows **Unlocked** when online police >= `minPolice`. Force it from another script:
```lua
exports['prime-scoreboard']:SetRobberyState('fleeca', false) -- force locked (eg: cooldown)
exports['prime-scoreboard']:SetRobberyState('fleeca', true)  -- force unlocked
exports['prime-scoreboard']:SetRobberyState('fleeca', nil)   -- back to automatic
```

## Jobs
Add your server's job names to each entry's `jobs = {...}` list in `Config.Jobs` (eg: `'ambulance'`).
With `Config.OnlyOnDuty = true` only on-duty players are counted.
