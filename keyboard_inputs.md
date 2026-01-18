# Elite Dangerous Keyboard Input Reference

This document lists all possible key combinations that can be used with the `SendKey.ahk` script for Elite Dangerous.

## Usage

```bash
SendKey.ahk <key_combination> [additional_combinations...]
SendKey.ahk <count> <key_combination>
```

## Single Keys

### Navigation Keys
| Parameter | Key | Description |
|-----------|-----|-------------|
| `up_arrow` | Up Arrow | Navigate up |
| `down_arrow` | Down Arrow | Navigate down |
| `left_arrow` | Left Arrow | Navigate left |
| `right_arrow` | Right Arrow | Navigate right |
| `page_up` | Page Up | Page up |
| `page_down` | Page Down | Page down |
| `home` | Home | Home |
| `end` | End | End |
| `insert` | Insert | Insert |
| `delete` | Delete | Delete |
| `enter` | Enter | Confirm/Select |
| `esc` | Escape | Cancel/Back |
| `backspace` | Backspace | Delete/Back |
| `tab` | Tab | Next field |
| `space` | Space | UI Select |

### Letter Keys (a-z)
All letters from a to z can be used individually. Examples:
- `t` - Select Target
- `g` - Cycle Next Target
- `h` - Select Highest Threat
- `j` - Hyperspace
- `z` - Toggle Flight Assist
- `w` - Forward Thrust
- `s` - Backward Thrust
- `q` - Left Thrust
- `e` - Right Thrust
- `r` - Up Thrust
- `f` - Down Thrust

### Number Keys (0-9)
All numbers 0-9 can be used. Examples:
- `0` - Set Speed Zero
- `1` through `9` - Various speed and targeting commands

### Numpad Keys
| Parameter | Key |
|-----------|-----|
| `numpad_0` | Numpad 0 |
| `numpad_1` | Numpad 1 |
| `numpad_2` | Numpad 2 |
| ... | ... |
| `numpad_9` | Numpad 9 |

### Special Keys
| Parameter | Key |
|-----------|-----|
| `minus` | - (Minus/Hyphen) |
| `equals` | = (Equals/Plus) |

## Modifier Keys

### Available Modifiers
| Parameter | Key |
|-----------|-----|
| `lalt` | Left Alt |
| `ralt` | Right Alt |
| `lctrl` | Left Control |
| `rctrl` | Right Control |
| `lshift` | Left Shift |
| `rshift` | Right Shift |

## Key Combinations

### Single Modifier + Key
Format: `modifier+key`

**Examples:**
| Command | Keys Pressed | Elite Dangerous Function |
|---------|--------------|--------------------------|
| `lalt+t` | Left Alt + T | (Custom binding) |
| `lctrl+w` | Left Ctrl + W | Forward Key |
| `lalt+s` | Left Alt + S | Backward Key |
| `lalt+j` | Left Alt + J | Supercruise |
| `ralt+j` | Right Alt + J | Hyper/Supercruise Combo |
| `lalt+g` | Left Alt + G | Cycle Previous Target |
| `lctrl+h` | Left Ctrl + H | Cycle Previous Hostile Target |
| `lctrl+y` | Left Ctrl + Y | Cycle Previous Subsystem |
| `lctrl+1` | Left Ctrl + 1 | Target Wingman 0 |
| `lctrl+2` | Left Ctrl + 2 | Target Wingman 1 |
| `lctrl+3` | Left Ctrl + 3 | Target Wingman 2 |
| `lctrl+4` | Left Ctrl + 4 | Select Target's Target |
| `lctrl+5` | Left Ctrl + 5 | Wing Nav Lock |
| `lctrl+numpad_1` | Left Ctrl + Numpad 1 | Primary Fire |
| `lctrl+numpad_2` | Left Ctrl + Numpad 2 | Secondary Fire |

### Double Modifier + Key
Format: `modifier1+modifier2+key`

**Examples:**
| Command | Keys Pressed | Elite Dangerous Function |
|---------|--------------|--------------------------|
| `lctrl+lalt+e` | Left Ctrl + Left Alt + E | (Custom binding) |
| `lctrl+lalt+s` | Left Ctrl + Left Alt + S | Target Next Route System |
| `lctrl+lalt+r` | Left Ctrl + Left Alt + R | Deploy Heat Sink |

### With Numbers
**Examples:**
| Command | Keys Pressed | Elite Dangerous Function |
|---------|--------------|--------------------------|
| `minus+1` | Minus + 1 | Set Speed -100% |
| `minus+2` | Minus + 2 | Set Speed -75% |
| `minus+3` | Minus + 3 | Set Speed -50% |
| `minus+4` | Minus + 4 | Set Speed -25% |
| `equals+1` | Equals + 1 | Set Speed 25% |
| `equals+2` | Equals + 2 | Set Speed 50% |
| `equals+3` | Equals + 3 | Set Speed 75% |
| `equals+4` | Equals + 4 | Set Speed 100% |

## Common Elite Dangerous Bindings

### Ship Controls
| Command | Function |
|---------|----------|
| `w` | Forward Thrust |
| `s` | Backward Thrust |
| `q` | Thrust Left |
| `e` | Thrust Right |
| `r` | Thrust Up |
| `f` | Thrust Down |
| `z` | Toggle Flight Assist |
| `tab` | Boost |

### Targeting
| Command | Function |
|---------|----------|
| `t` | Select Target |
| `g` | Cycle Next Target |
| `lalt+g` | Cycle Previous Target |
| `h` | Select Highest Threat |
| `lalt+h` | Cycle Next Hostile Target |
| `lctrl+h` | Cycle Previous Hostile Target |

### Subsystems
| Command | Function |
|---------|----------|
| `y` | Cycle Next Subsystem |
| `lctrl+y` | Cycle Previous Subsystem |

### Navigation
| Command | Function |
|---------|----------|
| `j` | Hyperspace Jump |
| `lalt+j` | Supercruise |
| `0` | Set Speed to Zero |

### UI Navigation
| Command | Function |
|---------|----------|
| `up_arrow` | UI Up |
| `down_arrow` | UI Down |
| `left_arrow` | UI Left |
| `right_arrow` | UI Right |
| `space` | UI Select |
| `esc` | UI Back |

### Wingman Targeting
| Command | Function |
|---------|----------|
| `lctrl+1` | Target Wingman 0 |
| `lctrl+2` | Target Wingman 1 |
| `lctrl+3` | Target Wingman 2 |
| `lctrl+4` | Select Target's Target |
| `lctrl+5` | Wing Nav Lock |

## Advanced Usage

### Repeat Commands
Execute the same command multiple times with a delay:

```bash
# Press down arrow 4 times
SendKey.ahk 4 down_arrow

# Press Alt+G 3 times
SendKey.ahk 3 lalt+g
```

### Chained Commands
Execute multiple commands in sequence with 500ms delays:

```bash
# Navigate menu: down twice, then enter
SendKey.ahk down_arrow down_arrow enter

# Target and engage: select target, cycle subsystem, fire
SendKey.ahk t y lctrl+numpad_1
```

### Complex Sequences
Combine repeats and combinations:

```bash
# Navigate down 3 times, select with modifier, then confirm
SendKey.ahk 3 down_arrow lctrl+1 enter

# Multiple targeting operations
SendKey.ahk t 2 y lctrl+h enter
```

## Script Timing

- **Key Hold Duration**: 100ms
- **Delay Between Commands**: 500ms
- **Key Press/Release**: Properly sequenced for game recognition

## Notes

- All commands are case-insensitive
- Modifier keys are pressed in order and released in reverse order
- The script is optimized for Elite Dangerous input handling
- Use lowercase for all parameters (e.g., `lalt+t` not `LALT+T`)
- Combinations use `+` to separate modifiers and keys (no spaces)

## Examples in Context

```bash
# Quick target selection
SendKey.ahk t

# Target and attack sequence
SendKey.ahk t y lctrl+numpad_1

# Navigate to supercruise
SendKey.ahk lalt+j

# Emergency evasive: boost and flight assist off
SendKey.ahk tab z

# UI navigation in menus
SendKey.ahk 3 down_arrow enter

# Wingman commands
SendKey.ahk lctrl+1 lctrl+4
```
