# Elite Dangerous Data Interface Research

## Overview
Elite Dangerous provides extensive real-time data access through **JSON files** that are continuously updated while the game is running. This allows external applications to read game state, events, and ship status.

## Key Data Sources

### 1. **Journal Files** (Primary Event Stream)
**Location:** `%USERPROFILE%\Saved Games\Frontier Developments\Elite Dangerous\`

**File Format:** `Journal.[timestamp].log` (multiple files, one per game session)

**Content:** JSON event logs for everything that happens in-game
- Ship events (docking, undocking, landing gear, hardpoints, etc.)
- Combat events (interdiction, bounties, kills)
- Travel events (FSD jumps, supercruise, location changes)
- Trade events (buying, selling, market data)
- Exploration events (scans, discoveries, FSS)
- Station services (refueling, repairs, outfitting)
- And much more...

**Example Journal Entries:**
```json
{"timestamp":"2025-12-29T14:32:15Z", "event":"LandingGearToggle", "LandingGearState":"deployed"}
{"timestamp":"2025-12-29T14:32:16Z", "event":"Docked", "StationName":"Jameson Memorial", "StationType":"Orbis"}
{"timestamp":"2025-12-29T14:35:00Z", "event":"FSDJump", "StarSystem":"Sol", "StarPos":[0.0,0.0,0.0], "JumpDist":15.234}
{"timestamp":"2025-12-29T14:36:10Z", "event":"HardpointsToggle", "Hardpoints":"Deployed"}
```

### 2. **Status.json** (Real-Time Ship State)
**Location:** `%USERPROFILE%\Saved Games\Frontier Developments\Elite Dangerous\Status.json`

**Content:** Current ship and player status (updated every second)
- **Flags** (bitfield) indicating:
  - Docked (bit 0)
  - Landed (bit 1)
  - Landing gear deployed (bit 2)
  - Hardpoints deployed (bit 3)
  - Cargo scoop deployed (bit 5)
  - Lights on (bit 6)
  - In supercruise (bit 7)
  - Silent running (bit 11)
  - And 20+ more status flags
- Current fuel level
- Latitude/Longitude (on planet surfaces)
- Heading
- Selected firegroup
- Legal status
- Body name
- And more...

**Example Status.json:**
```json
{
  "timestamp":"2025-12-29T14:35:22Z",
  "event":"Status",
  "Flags":16842764,
  "Flags2":0,
  "Pips":[4,8,0],
  "FireGroup":0,
  "GuiFocus":0,
  "Fuel":{"FuelMain":32.0,"FuelReservoir":0.63},
  "Cargo":12,
  "LegalState":"Clean"
}
```

**Status Flags (Important Ones):**
```
Bit 0: Docked
Bit 1: Landed
Bit 2: Landing Gear Down
Bit 3: Hardpoints Deployed
Bit 4: FlightAssist Off
Bit 5: Cargo Scoop Deployed
Bit 6: Lights On
Bit 7: In Supercruise
Bit 8: FSD Charging
Bit 9: FSD Cooldown
Bit 10: Low Fuel Warning (<25%)
Bit 11: Overheating (>100%)
Bit 12: Has Lat/Long
Bit 13: In Danger
Bit 14: Being Interdicted
Bit 15: In Main Ship
Bit 16: In Fighter
Bit 17: In SRV
Bit 18: HUD Analysis Mode
Bit 19: Night Vision
Bit 20: Altitude from Average Radius
Bit 21: FSD Mass Locked
Bit 22: FSD Charging (hyperspace)
Bit 23: FSD Mass Locked
Bit 24: Scooping Fuel
Bit 25: Silent Running
Bit 26: In Supercruise
Bit 27: Shields Up
Bit 28: Landing Gear Down
Bit 29: Being Interdicted
```

### 3. **Other Useful Files**
- **Cargo.json** - Current cargo hold contents
- **Market.json** - Station commodity market data
- **ModulesInfo.json** - Ship module information
- **NavRoute.json** - Current route information
- **Outfitting.json** - Station outfitting availability
- **Shipyard.json** - Station shipyard availability
- **ShipLocker.json** - On-foot inventory (Odyssey)
- **Backpack.json** - Current backpack contents (Odyssey)

## Reading the Data with AutoHotkey

### Example 1: Monitor Landing Gear State
```autohotkey
; Read Status.json to check landing gear state
GetLandingGearState() {
    statusFile := A_UserProfile "\Saved Games\Frontier Developments\Elite Dangerous\Status.json"
    
    if !FileExist(statusFile)
        return -1  ; File not found
    
    FileRead, jsonData, %statusFile%
    
    ; Parse JSON (requires JSON.ahk library or COM object)
    ; Bit 2 = Landing Gear
    ; You'd need to parse the JSON and check bit 2 of the Flags field
    
    return gearState
}
```

### Example 2: Monitor Journal for Events
```autohotkey
; Watch the journal directory for new events
journalPath := A_UserProfile "\Saved Games\Frontier Developments\Elite Dangerous\"

; Get the most recent journal file
Loop, %journalPath%Journal.*.log
{
    latestJournal := A_LoopFileFullPath
}

; Read and parse journal entries
FileRead, journalData, %latestJournal%

; Each line is a separate JSON event
Loop, Parse, journalData, `n, `r
{
    ; Parse each line as JSON
    ; Look for specific events like "LandingGearToggle", "Docked", etc.
}
```

## Implementation Strategies

### Option 1: Polling Status.json
- Read `Status.json` periodically (every 100-500ms)
- Check specific flag bits for current state
- **Pros:** Real-time status updates
- **Cons:** Requires JSON parsing in AHK

### Option 2: Monitor Journal Files
- Watch for file changes in journal directory
- Parse new lines as they're written
- **Pros:** Event-driven, captures all game events
- **Cons:** More complex, requires file watching

### Option 3: Use Existing Tools/Libraries
Several community projects already handle this:

**EDDI (Elite Dangerous Data Interface)**
- C# application that monitors journal/status files
- Can integrate with VoiceAttack
- Provides events and variables
- GitHub: https://github.com/EDCD/EDDI

**EliteAPI (C# Library)**
- .NET library for reading ED files
- Provides clean event-driven API
- GitHub: https://github.com/EliteAPI/EliteAPI

**ED-Journal (Python)**
- Python library for journal parsing
- GitHub: https://github.com/Artanicus/ed-journal

## Recommended Approach for AHK

For AutoHotkey integration, I recommend:

1. **Use a JSON library for AHK**
   - JSON.ahk: https://github.com/cocobelgica/AutoHotkey-JSON

2. **Create a Status Monitor**
   ```autohotkey
   ; Include JSON library
   #Include JSON.ahk
   
   ; Set timer to check status every 200ms
   SetTimer, CheckEliteStatus, 200
   return
   
   CheckEliteStatus:
       statusFile := A_UserProfile "\Saved Games\Frontier Developments\Elite Dangerous\Status.json"
       
       if !FileExist(statusFile)
           return
       
       FileRead, jsonText, %statusFile%
       status := JSON.Load(jsonText)
       
       flags := status.Flags
       
       ; Check specific bits
       global LandingGearDown := (flags & 0x04) ? 1 : 0  ; Bit 2
       global HardpointsDeployed := (flags & 0x08) ? 1 : 0  ; Bit 3
       global CargoScoopDeployed := (flags & 0x20) ? 1 : 0  ; Bit 5
       global LightsOn := (flags & 0x40) ? 1 : 0  ; Bit 6
       global SilentRunning := (flags & 0x2000000) ? 1 : 0  ; Bit 25
       
       return
   ```

3. **Visual Feedback**
   - Display on-screen indicators showing current state
   - Update WigiDesk LEDs if it supports feedback

## Documentation Resources

- **Official Journal Documentation:** https://elite-journal.readthedocs.io/
- **EDCD (Elite Dangerous Community Developers):** https://github.com/EDCD
- **Frontier Developer Forum:** https://forums.frontier.co.uk/forums/elite-dangerous-development/

## Next Steps

1. Install JSON library for AutoHotkey
2. Create status monitoring script
3. Add visual feedback (tooltips, GUI, or WigiDesk LEDs)
4. Optionally: Parse journal for specific events you care about
5. Consider using EDDI if you want voice feedback and VoiceAttack integration

## File Locations Summary

```
%USERPROFILE%\Saved Games\Frontier Developments\Elite Dangerous\
├── Journal.[timestamp].log  (event logs)
├── Status.json              (real-time status)
├── Cargo.json
├── Market.json
├── ModulesInfo.json
├── NavRoute.json
├── Shipyard.json
└── Outfitting.json
```

---

*This research compiled on December 29, 2025*
