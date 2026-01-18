# EliteHotkeyHUD

An AutoHotkey v2 toolkit providing convenient hotkeys/macros for Elite Dangerous plus a real-time HUD overlay (Status.json).

## Download (Easy Install ZIP)

When this project is published to GitHub, the easiest way to install is:

1. Go to the repo’s **Releases** page
2. Download the latest ZIP (it contains the scripts + config + docs)
3. Extract to a folder (e.g. `C:\Games\EliteAHK\`)
4. Edit `EliteDangerousConfig.json` to match your Elite bindings
5. Run `EliteDangerous.ahk`

## ⚠️ Important: Customization Required

**This configuration contains my personal Elite Dangerous keybindings for a Saitek X56 HOTAS setup.** You will need to modify `EliteDangerousConfig.json` to match your own control setup:

- **Keybindings are personal** - Everyone configures Elite Dangerous controls differently
- **This is configured for X56 HOTAS** - If you use different hardware, your bindings will differ
- Edit the `"keybindings"` section in `EliteDangerousConfig.json` to match YOUR Elite keybinds
- Update the `"auto_docking"` sequence if you use different panel navigation keys
- Adjust `"auto_honk"` fire group and fire button to match your ship loadout
- The script will NOT work correctly with default settings unless your bindings match mine

**How to customize:** See the [Configuration File](#configuration-file) and [Configuring Elite Dangerous Keybindings](#configuring-elite-dangerous-keybindings) sections below.

## Installation

1. Install [AutoHotkey v2.0](https://www.autohotkey.com/) (**v2 required!**)
2. Double-click `EliteDangerous.ahk` to run the script
3. The script works globally and automatically activates Elite Dangerous when triggered
4. **A customizable status display window will appear** showing real-time Elite Dangerous status

### WigiDesk usage (keyboard-only)

WigiDesk can only send standard keyboard text/keys. This project is designed around that:

- Configure Elite’s **Secondary** bindings to keyboard combos
- Configure WigiDesk buttons to trigger those same combos (or trigger the AHK hotkeys)
- The modifier tokens in this repo (e.g. `lctrl`, `lalt`) are intentional and map to Left Ctrl/Left Alt

**Compilation to EXE:** AutoHotkey scripts can be compiled into standalone Windows executable (.exe) files that don't require AutoHotkey to be installed. Right-click the .ahk file and select "Compile Script" (requires Ahk2Exe compiler).

**Note:** This script requires **AutoHotkey v2.0**. If you have v1.1 installed, a backup of the v1 version is saved as `EliteDangerous_v1_backup.ahk`.

## Status Monitoring

The script includes **real-time status monitoring** that reads Elite Dangerous's Status.json file with fully configurable display options.

### Status Display Features:
- **Always-on-top customizable overlay** showing current ship status
- Updates every 200ms with live data from Status.json
- **Fully configurable** via `EliteDangerousConfig.json` (position, size, transparency)
- Shows comprehensive ship status:
  - Landing Gear (UP/DOWN)
  - Hardpoints (DEPLOYED/RETRACTED)
  - Cargo Scoop (DEPLOYED/RETRACTED)
  - Ship Lights (ON/OFF)
  - Silent Running (ACTIVE/OFF)
  - HUD Mode (COMBAT/ANALYSIS)
  - Supercruise status
  - FSD charging/cooldown state
  - Docked/Landed status
  - Shield status (UP/DOWN)
  - No-Fire Zone detection (within 7.5km of station)
  - **Fuel Level** (tons remaining, red when low)
  - **Cargo Count** (items in hold)
  - **Firegroup** (A, B, C, D, etc.)
  - **Temperature** (NORMAL/HOT/COLD/OVERHEATING with color coding)
  - Current location/body name
  - Destination (if route plotted)

### Configuration System
All settings are stored in `EliteDangerousConfig.json`:
- **GUI Position**: `x_position`, `y_position` - Screen coordinates
- **GUI Size**: `width` (pixels), `height` (pixels, 0 = auto-size)
- **Transparency**: 0-255 (lower = more transparent)
- **Keybindings**: All Elite keybinds editable in JSON
- **Auto-Docking Sequence**: Fully customizable key sequence
- **Auto-Honk**: Enable/disable and configure fire group
- **Config Reload**: Press **Ctrl+Alt+R** to reload config without restarting

### Auto-Docking Feature
The script monitors journal events and can automatically:
- **Detect when entering station no-fire zones** (within 7.5km)
- **Automatically request docking** when approaching stations
- **Navigate left panel UI** to request docking permission
- **Set throttle to zero** after docking granted
- Show real-time notifications for docking status
- **Fully configurable sequence** in config file
- Toggle on/off with **Numpad Enter**

### Auto-Honk Feature
Automatically fires discovery scanner after hyperspace jumps with full configuration support:
- **Detects FSD jump completion** from Status.json
- **Automatically switches to configured fire group** (A-H)
- **Uses your configured fire button** (works with any keybinding)
- **Holds fire button** for configurable duration (default 6 seconds) using `hold=` parameter
- **Returns to original fire group** after scanning
- **Fully configurable** - fire group, fire key, hold duration, and delay
- Toggle on/off with **Numpad /** (Divide)
- Supports any button configuration (mouse, HOTAS, keyboard)

**How the Hold Feature Works:**
The auto-honk uses the `hold=` parameter in SendKey.ahk to physically hold down the fire button for the specified duration (default 6000ms = 6 seconds), ensuring the discovery scanner fully charges before release.

### Status Display Controls:
- **Numpad . (Dot)** - Toggle status display on/off
- **Numpad Enter** - Toggle auto-docking on/off
- **Numpad /** - Toggle auto-honk on/off
- **Ctrl+Alt+R** - Reload configuration from JSON file
- **Ctrl+Shift+Numpad 0** - Exit script

## G.Skill WigiDesk Compatibility (Optional)

This script works standalone with your keyboard numpad, and is also designed for external devices like the G.Skill WigiDesk:
- Hotkeys work globally (even when Elite isn't focused)
- Automatically activates Elite Dangerous window before sending commands
- Status display provides visual feedback so you know the current state before pressing keys
- Perfect for external macro keypads, stream decks, and standard keyboards
- **No special hardware required** - works with any keyboard numpad

## Keybind Mapping

**⚠️ These are MY keybindings** - yours will likely be different! Check your Elite Dangerous Options > Controls to see your actual bindings.

All hotkeys work globally. The script automatically activates Elite Dangerous before sending commands:

| Function | Your Elite Keybind | AHK Hotkey | Status Display | Status |
|----------|-------------------|------------|----------------|--------|
| Landing Gear | `Insert` | **Numpad 0** | Shows UP/DOWN | ✅ Working |
| Galaxy Map | `Right Alt + G` | **Numpad 1** | - | ✅ Working |
| System Map | `Right Alt + M` | **Numpad 2** | - | ✅ Working |
| Cargo Scoop | `Home` | **Numpad 3** | Shows status | ✅ Working |
| Quick Comms | `Enter` | **Numpad 4** | - | ✅ Working |
| Recall/Dismiss Ship | `Left Alt + R` | **Numpad 5** | - | ✅ Working |
| Supercruise | `Left Alt + J` | **Numpad 6** | Shows status | ✅ Working |
| Combat/Analysis Mode | `Left Ctrl + Left Alt + I` | **Numpad 7** | Shows mode | ✅ Working |
| FSS Scanner | `Left Ctrl + Right Alt + S` | **Numpad 8** | - | ✅ Working |
| **Toggle Status Display** | - | **Numpad .** | Show/Hide | ✅ Working |
| **Toggle Auto-Docking** | - | **Numpad Enter** | Enable/Disable | ✅ Working |
| **Toggle Auto-Honk** | - | **Numpad /** | Enable/Disable | ✅ Working |
| **Reload Config** | - | **Ctrl+Alt+R** | Updates settings | ✅ Working |
| **Exit Script** | - | **Ctrl+Shift+Numpad 0** | Close script | ✅ Working |

## Important Notes

### 📡 Supercruise Assist
Supercruise Assist is NOT a keybind - it's an optional ship module. To use it:
1. Purchase and install the "Supercruise Assist" module on your ship
2. Use the Supercruise hotkey (Numpad 6 or Left Alt + J) to engage
3. The assist will automatically engage if the module is installed

### 🎯 SendKey Integration
The script uses an external `SendKey.ahk` utility for reliable key input:
- Sends keys using Event mode with configurable delays
- More reliable than standard Send commands for Elite Dangerous
- All keybindings are defined in `EliteDangerousConfig.json`
- **Supports `delay=` parameter** - Insert delays between key presses
- **Supports `hold=` parameter** - Hold keys for specified milliseconds (used for auto-honk)
- **Supports `#` prefix** - Send literal numeric keys (e.g., `#0` sends "0" key, not repeat count)
- **Repeat count support** - `3 space` presses space 3 times

**SendKey.ahk Examples:**
```bash
SendKey.ahk down_arrow enter              # Press down arrow, then enter
SendKey.ahk 4 down_arrow                  # Press down arrow 4 times
SendKey.ahk lalt+t                        # Press Left Alt + T
SendKey.ahk delay=1000 space              # Wait 1 second, then press space
SendKey.ahk hold=6000 lctrl+numpad_1     # Hold Left Ctrl + Numpad 1 for 6 seconds
SendKey.ahk #0 #1 #2                     # Press literal keys 0, 1, 2 (not repeat counts)
```

**Key Features:**
- Arguments with `+` are automatically quoted for proper parsing
- Numbers are normally interpreted as repeat counts
- Prefix with `#` to send literal number keys (e.g., `#0` sends zero key)
- Used internally by auto-docking and auto-honk features

### 💾 Configuration Files
- `EliteDangerousConfig.json` - All script settings and keybindings
- `KeyBindings_by_Mode.md` - Complete reference of Elite keybindings by mode (Ship/SRV/On Foot)
- `Custom.4.2.binds` - Copy of active Elite Dangerous keybindings file

## Configuration File

**⚠️ IMPORTANT:** All settings in `EliteDangerousConfig.json` reflect MY personal Elite Dangerous keybindings. You must modify these to match your own control setup.

All settings are stored in `EliteDangerousConfig.json` for easy customization:

### GUI Settings (`status_gui`)
```json
"status_gui": {
  "enabled": true,
  "x_position": 10,        // Screen X position in pixels
  "y_position": 10,        // Screen Y position in pixels
  "width": 280,            // GUI width in pixels
  "height": 0,             // GUI height (0 = auto-size)
  "transparency": 200,     // 0-255 (lower = more transparent)
  "check_interval": 200    // Status update interval in milliseconds
}
```

### Keybindings (`keybindings`)
All Elite Dangerous keybinds can be customized:
```json
"keybindings": {
  "landing_gear": "insert",
  "cargo_scoop": "home",
  "galaxy_map": "ralt+g",
  // ... and more
}
```

### Auto-Docking (`auto_docking`)
Customize the entire docking sequence:
```json
"auto_docking": {
  "enabled": true,
  "sequence": [
    "rctrl+e",           // Open left panel
    "delay=2000",        // Wait 2 seconds
    "ralt",              // Switch to Contacts tab
    "s", "w", "d",       // Navigate menu
    "space",             // Select
    "delay=2000",        // Wait for response
    "a",                 // Navigate to option
    "delay=2000",        // Wait
    "lalt",              // Close panel
    "delay=200",         // Wait
    "rctrl+e",           // Reopen panel
    "delay=200",         // Wait
    "backspace",         // Go back
    "#0"                 // Press literal "0" key (# prefix prevents interpretation as repeat count)
  ]
}
```

**Note:** Use `#` prefix for literal number keys in sequences (e.g., `#0`, `#1`) to prevent them from being interpreted as repeat counts.

### Auto-Honk (`auto_honk`)
Configure automatic discovery scanner with extensible fire button support:
```json
"auto_honk": {
  "enabled": true,
  "fire_group": 3,              // Fire group with discovery scanner (0-7 = A-H)
  "fire_key": "primary_fire",   // Keybinding name to use (looks up from keybindings section)
  "hold_duration": 6000,        // How long to hold fire button in milliseconds
  "delay_after_jump": 1500      // Delay in ms after jump before activating
}
```

**Fire Key Options:**
- Use any keybinding name from your `keybindings` section
- Common options: `"primary_fire"`, `"secondary_fire"`, `"discovery_scanner"`
- The script will look up the actual key from your keybindings and hold it for the configured duration
- This allows auto-honk to work with any button configuration (mouse, HOTAS, keyboard)

**Reload Config:** Press **Ctrl+Alt+R** to reload settings without restarting the script!

## Audio Device Management

The package includes audio device switching capability for gaming setups with multiple audio devices.

### Audio Device Configuration (`audio_devices`)
Configure audio profiles to switch between different audio devices:
```json
"audio_devices": {
  "playback": {
    "gaming": "Speakers (Realtek High Definition Audio)",
    "default": "Speakers (Realtek High Definition Audio)"
  },
  "recording": {
    "gaming": "Microphone (Realtek High Definition Audio)",
    "default": "Microphone (Realtek High Definition Audio)"
  },
  "profiles": [
    {
      "name": "Elite Dangerous",
      "playback": "gaming",
      "recording": "gaming",
      "enabled": true
    }
  ]
}
```

**How it works:**
- Define named audio devices in `playback` and `recording` sections
- Create profiles that reference those devices
- Run `SetAudioDevice.ahk` to switch to first enabled profile
- Or run `SetAudioDevice.ahk "Profile Name"` for specific profile
- Requires **NirCmd** utility (free download from nirsoft.net)

**Requirements:**
- Download [NirCmd](https://www.nirsoft.net/utils/nircmd.html) (free utility)
- Place `nircmd.exe` in the script directory
- Configure your device names (see Windows Sound Settings for exact names)

## Elite Dangerous App Management

Automatically start and stop Elite Dangerous companion applications.

### App Management Configuration (`elite_apps`)
Configure which applications to open/close with Elite Dangerous:
```json
"elite_apps": [
  {
    "name": "EliteDangerous AHK Script",
    "type": "script",
    "path": "EliteDangerous.ahk",
    "enabled": true
  },
  {
    "name": "ED Market Connector",
    "type": "process",
    "process_name": "EDMarketConnector.exe",
    "paths": [
      "C:\\Program Files (x86)\\EDMarketConnector\\EDMarketConnector.exe",
      "C:\\Program Files\\EDMarketConnector\\EDMarketConnector.exe"
    ],
    "enabled": true
  }
]
```

**App Types:**
- `"type": "script"` - AutoHotkey scripts (uses `path` relative to script dir)
- `"type": "process"` - Executables (uses `process_name` for closing, `paths` array for opening)
- `"store_id"` - Optional Microsoft Store app identifier
- `"enabled"` - Set to false to disable without removing

**Usage:**
- `OpenEliteApps.ahk` - Opens all enabled applications
- `CloseEliteApps.ahk` - Closes all enabled applications
- Add/remove apps by editing the configuration
- Supports environment variables: %LOCALAPPDATA%, %APPDATA%, %PROGRAMFILES%

## Customization

To change the hotkeys, edit `EliteDangerousConfig.json`:
- All keybindings are stored in the `"keybindings"` section
- Simply change the value (e.g., `"landing_gear": "insert"`)
- Use the reload hotkey (**Ctrl+Alt+R**) to apply changes without restarting

Example keybinding format:
```json
"landing_gear": "insert",          // Single key
"galaxy_map": "ralt+g",            // Modifier + key (ralt = Right Alt)
"system_map": "lctrl+lalt+i"       // Multiple modifiers
```

Supported modifiers: `lctrl`, `rctrl`, `lalt`, `ralt`, `lshift`, `rshift`

## Configuring Elite Dangerous Keybindings

### Understanding Elite's Dual Keybind System

In Elite Dangerous Options (Ship Controls, General Controls, SRV Controls, and On Foot Controls), most actions have **two configuration fields**:

1. **Primary Binding (Left Field)**: 
   - Typically reserved for HOTAS (joystick and throttle) controls
   - Best practice: Use this exclusively for your flight stick buttons and throttle inputs
   - Example: Button 1, POV Hat, Throttle Axis

2. **Secondary Binding (Right Field)**:
   - Alternative input for the same action
   - **Recommended for keyboard combinations** used by this AutoHotkey script
   - Can be any input, but keeping it separate from HOTAS improves organization
   - Example: `Insert`, `Right Alt + G`, `Left Ctrl + Numpad 1`

**Important Notes:**
- You can configure any input in either field, but keeping HOTAS separate from keyboard improves clarity
- This script uses your **keyboard bindings** (typically in the secondary field)
- Some key combinations may be trapped by Windows (e.g., `Win+L`, `Ctrl+Alt+Del`)
- If a key combination doesn't work, try using different modifier keys or check Windows shortcuts

**Example Configuration in Elite:**
```
Landing Gear
  Primary:   [Joy Button 5]     ← Your HOTAS button
  Secondary: [Insert]            ← Keyboard key used by this script
```

## Source Keybinds File

**⚠️ This is MY keybinds file for Saitek X56 HOTAS** - your file location and bindings will be different!
This script was originally generated from my Elite Dangerous keybinds file:
```
C:\Users\mwmik\AppData\Local\Frontier Developments\Elite Dangerous\Options\Bindings\Custom.3.0.binds
```

**To use this script with YOUR keybindings:**
1. Find your own `.binds` file in the location above (filename will vary)
2. Open it to see your configured keys
3. Update `EliteDangerousConfig.json` to match YOUR keybindings (especially if you don't use X56)
4. Test each function in-game to verify correct operation

A copy has been saved to the workspace for reference.

## Troubleshooting

**Script not working?**
- Ensure Elite Dangerous is running (doesn't need to be in focus)
- Check that the game executable is `EliteDangerous64.exe`
- Verify your in-game keybinds match those in `EliteDangerousConfig.json`
- Make sure AutoHotkey script is running (check system tray)
- Try reloading config with **Ctrl+Alt+R**

**Config changes not applying?**
- Press **Ctrl+Alt+R** to reload configuration
- Check the tooltip that appears - it shows the loaded values
- Ensure JSON syntax is valid (no missing commas, quotes, or brackets)
- If compiled to .exe, recompile after changing the config file location

**Status display not updating?**
- Check that Status.json exists at: `%USERPROFILE%\Saved Games\Frontier Developments\Elite Dangerous\Status.json`
- Verify Elite Dangerous is running and not just the launcher
- Status updates every 200ms (configurable in `check_interval`)

**Want to use different keys?**
- Edit the hotkey assignments in the script itself (the `Numpad0::` lines)
- Or use external device software (WigiDesk, Stream Deck, etc.) to map macro keys to numpad keys

**Compiling to EXE:**
- Right-click `EliteDangerous.ahk` and select "Compile Script"
- Or use Ahk2Exe.exe included with AutoHotkey v2
- The .exe will work on any Windows PC without AutoHotkey installed
- Keep `EliteDangerousConfig.json`, `SendKey.ahk`, and `JSON.ahk` in the same folder as the .exe

## Files in This Package

- **EliteDangerous.ahk** - Main script with monitoring and automation
- **EliteDangerousConfig.json** - Configuration file (all settings)
- **SendKey.ahk** - Key sending utility for reliable input
- **JSON.ahk** - JSON parser for Status.json and config file
- **SetAudioDevice.ahk** - Audio device profile switcher (requires NirCmd)
- **OpenEliteApps.ahk** - Opens configured Elite Dangerous companion apps
- **CloseEliteApps.ahk** - Closes configured Elite Dangerous companion apps
- **KeyBindings_by_Mode.md** - Complete keybinding reference by mode
- **Custom.4.2.binds** - Copy of Elite Dangerous keybindings file
- **README.md** - This documentation

## Packaging / Releases (Maintainers)

This repo includes a packaging script and a GitHub Actions workflow to publish a downloadable ZIP.

- Build a ZIP locally (PowerShell): `powershell -ExecutionPolicy Bypass -File .\tools\package.ps1 -Version dev`
- Create a public downloadable ZIP on GitHub: push a tag like `v1.0.0` (workflow: `.github/workflows/release.yml`)

## My Elite Dangerous Control Configuration

This script was built for my personal control setup:
- **HOTAS**: Saitek X56 Rhino (Primary flight controls on stick/throttle)
- **Keyboard**: Secondary/alternative bindings for non-flight functions
- **This AHK script**: Uses keyboard bindings only (for external device compatibility)

**Your setup is likely different!** Adjust `EliteDangerousConfig.json` to match your hardware and preferences.

---

*Script last updated: January 3, 2026*
*Based on Custom.4.2.binds keybindings file (X56 HOTAS configuration)*
