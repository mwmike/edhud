#Requires AutoHotkey v2.0
; ==============================================================================
; Elite Dangerous AutoHotkey Script (v2)
; ==============================================================================
; This script provides custom hotkeys for Elite Dangerous functions
; Includes real-time status monitoring from Status.json
; Compatible with G.Skill WigiDesk device
; AutoHotkey v2 compatible
; ==============================================================================

#SingleInstance Force
SendMode "Input"
SetWorkingDir A_ScriptDir

; Include JSON parser
#Include JSON.ahk

; ==============================================================================
; CONFIG LOADING
; ==============================================================================
global Config := Map()
LoadConfig() {
    global Config
    configFile := A_ScriptDir "\EliteDangerousConfig.json"
    
    try {
        configText := FileRead(configFile)
        Config := JSON_Parse(configText)
        return true
    } catch as err {
        MsgBox("Failed to load EliteDangerousConfig.json!`n`nError: " err.Message "`n`nFile: " configFile, "Config Error", "Icon!")
        return false
    }
}

; Reload configuration file
ReloadConfig() {
    if (LoadConfig()) {
        ; Update global variables from config
        global AutoDockOnNoFireZone := Config.Has("auto_docking") && Config["auto_docking"].Has("enabled") ? Config["auto_docking"]["enabled"] : true
        global AutoHonkEnabled := Config.Has("auto_honk") && Config["auto_honk"].Has("enabled") ? Config["auto_honk"]["enabled"] : true
        global DiscoveryScannerFireGroup := Config.Has("auto_honk") && Config["auto_honk"].Has("fire_group") ? Config["auto_honk"]["fire_group"] : 3
        global AutoHonkFireKey := Config.Has("auto_honk") && Config["auto_honk"].Has("fire_key") ? Config["auto_honk"]["fire_key"] : "primary_fire"
        global AutoHonkHoldDuration := Config.Has("auto_honk") && Config["auto_honk"].Has("hold_duration") ? Config["auto_honk"]["hold_duration"] : 6000
        global StatusGUIX := Config.Has("status_gui") && Config["status_gui"].Has("x_position") ? Config["status_gui"]["x_position"] : 10
        global StatusGUIY := Config.Has("status_gui") && Config["status_gui"].Has("y_position") ? Config["status_gui"]["y_position"] : 10
        global StatusGUIWidth := Config.Has("status_gui") && Config["status_gui"].Has("width") ? Config["status_gui"]["width"] : 280
        global StatusGUIHeight := Config.Has("status_gui") && Config["status_gui"].Has("height") ? Config["status_gui"]["height"] : 0
        global StatusGUITransparency := Config.Has("status_gui") && Config["status_gui"].Has("transparency") ? Config["status_gui"]["transparency"] : 200
        
        ; Show what was loaded for debugging
        debugInfo := "Config Loaded:`n"
        debugInfo .= "X: " StatusGUIX " Y: " StatusGUIY "`n"
        debugInfo .= "Width: " StatusGUIWidth " Height: " StatusGUIHeight "`n"
        debugInfo .= "Transparency: " StatusGUITransparency
        
        ; Recreate GUI with new settings
        global StatusGui
        if (StatusGui && StatusGui.Hwnd) {
            StatusGui.Destroy()
            CreateStatusGUI()
        }
        
        ToolTip debugInfo
        SetTimer () => ToolTip(), -3000
        return true
    }
    return false
}

; Load config at startup
if (!LoadConfig())
    ExitApp

; ==============================================================================
; SENDKEY FUNCTION - Uses external SendKey.ahk script
; ==============================================================================
SendKey(keys*) {
    ; Build command line arguments with proper quoting
    args := ""
    waitTime := 0
    
    for key in keys {
        args .= ' "' key '"'
        
        ; Check if this is a hold= or delay= parameter and account for it
        if (InStr(key, "hold=")) {
            holdStr := StrReplace(key, "hold=", "")
            if IsInteger(holdStr) {
                waitTime += Integer(holdStr)
            }
        } else if (InStr(key, "delay=")) {
            delayStr := StrReplace(key, "delay=", "")
            if IsInteger(delayStr) {
                waitTime += Integer(delayStr)
            }
        }
    }
    
    ; Run SendKey.ahk with the keys and wait for it to complete
    RunWait '"' A_AhkPath '" "' A_ScriptDir '\SendKey.ahk"' args, , "Hide"
    
    ; Small additional wait for safety
    Sleep(200)
}

; ==============================================================================
; GLOBAL VARIABLES
; ==============================================================================
global StatusFile := EnvGet("USERPROFILE") "\\Saved Games\\Frontier Developments\\Elite Dangerous\\Status.json"
global JournalDir := EnvGet("USERPROFILE") "\\Saved Games\\Frontier Developments\\Elite Dangerous\\"
global EliteStatus := Map()
global StatusCheckInterval := Config.Has("status_gui") && Config["status_gui"].Has("check_interval") ? Config["status_gui"]["check_interval"] : 200
global LastJournalFile := ""
global LastJournalSize := 0
global AutoDockOnNoFireZone := Config.Has("auto_docking") && Config["auto_docking"].Has("enabled") ? Config["auto_docking"]["enabled"] : true
global LeftPanelTab := 0  ; Track current left panel tab (0=Navigation, 1=Transactions, 2=Contacts)

; Status flag bits (Flags)
global BIT_DOCKED := 0
global BIT_LANDED := 1
global BIT_LANDING_GEAR := 2
global BIT_SHIELDS_UP := 3
global BIT_SUPERCRUISE := 4
global BIT_FLIGHT_ASSIST_OFF := 5
global BIT_HARDPOINTS := 6
global BIT_IN_WING := 7
global BIT_LIGHTS := 8
global BIT_CARGO_SCOOP := 9
global BIT_SILENT_RUNNING := 10
global BIT_SCOOPING_FUEL := 11
global BIT_FSD_MASS_LOCKED := 16
global BIT_FSD_CHARGING := 17
global BIT_FSD_COOLDOWN := 18
global BIT_LOW_FUEL := 19
global BIT_OVERHEATING := 20
global BIT_HAS_LAT_LONG := 21
global BIT_IN_DANGER := 22
global BIT_INTERDICTED := 23
global BIT_IN_SHIP := 24
global BIT_IN_FIGHTER := 25
global BIT_IN_SRV := 26
global BIT_HUD_ANALYSIS_MODE := 27
global BIT_NIGHT_VISION := 28
global BIT_FSD_JUMP := 30

; Status flag bits (Flags2)
global BIT2_ON_FOOT := 0
global BIT2_IN_TAXI := 1
global BIT2_IN_MULTICREW := 2
global BIT2_ON_FOOT_IN_STATION := 3
global BIT2_ON_FOOT_ON_PLANET := 4
global BIT2_AIM_DOWN_SIGHT := 5
global BIT2_LOW_OXYGEN := 6
global BIT2_LOW_HEALTH := 7
global BIT2_COLD := 8
global BIT2_HOT := 9
global BIT2_VERY_COLD := 10
global BIT2_VERY_HOT := 11
global BIT2_GLIDE_MODE := 12
global BIT2_ON_FOOT_IN_HANGAR := 13
global BIT2_ON_FOOT_SOCIAL_SPACE := 14
global BIT2_ON_FOOT_EXTERIOR := 15
global BIT2_BREATHABLE_ATMOSPHERE := 16
global BIT2_TELEPRESENCE_MULTICREW := 17
global BIT2_PHYSICAL_MULTICREW := 18
global BIT2_FSD_MASS_LOCKED := 19
global BIT2_FSD_CHARGING := 20
global BIT2_FSD_COOLDOWN := 21
global BIT2_SUPERCRUISE_ASSIST := 22

; FSD Jump tracking for auto-honk
global WasInFSDJump := false
global AutoHonkEnabled := Config.Has("auto_honk") && Config["auto_honk"].Has("enabled") ? Config["auto_honk"]["enabled"] : true
global DiscoveryScannerFireGroup := Config.Has("auto_honk") && Config["auto_honk"].Has("fire_group") ? Config["auto_honk"]["fire_group"] : 3
global AutoHonkFireKey := Config.Has("auto_honk") && Config["auto_honk"].Has("fire_key") ? Config["auto_honk"]["fire_key"] : "primary_fire"
global AutoHonkHoldDuration := Config.Has("auto_honk") && Config["auto_honk"].Has("hold_duration") ? Config["auto_honk"]["hold_duration"] : 6000

; No-fire zone tracking
global InNoFireZone := false
global NoFireZoneStation := ""

; GUI Variables
global ShowStatusGUI := Config.Has("status_gui") && Config["status_gui"].Has("enabled") ? Config["status_gui"]["enabled"] : true
global StatusGUIX := Config.Has("status_gui") && Config["status_gui"].Has("x_position") ? Config["status_gui"]["x_position"] : 10
global StatusGUIY := Config.Has("status_gui") && Config["status_gui"].Has("y_position") ? Config["status_gui"]["y_position"] : 10
global StatusGUIWidth := Config.Has("status_gui") && Config["status_gui"].Has("width") ? Config["status_gui"]["width"] : 280
global StatusGUIHeight := Config.Has("status_gui") && Config["status_gui"].Has("height") ? Config["status_gui"]["height"] : 0
global StatusGUITransparency := Config.Has("status_gui") && Config["status_gui"].Has("transparency") ? Config["status_gui"]["transparency"] : 200
global StatusGui := ""

; Elite Dangerous window detection and activation
ActivateElite() {
    ; Try to activate Elite Dangerous window
    if WinExist("ahk_exe EliteDangerous64.exe")
    {
        WinActivate "ahk_exe EliteDangerous64.exe"
        Sleep 50  ; Brief delay to ensure window is active
        return true
    }
    return false
}

; ==============================================================================
; STATUS MONITORING FUNCTIONS
; ==============================================================================

; Initialize status monitoring
InitStatusMonitoring() {
    global StatusCheckInterval
    
    ; Create status display GUI
    CreateStatusGUI()
    
    ; Start monitoring timers
    SetTimer UpdateEliteStatus, StatusCheckInterval
    SetTimer CheckJournalForEvents, 500  ; Check journal every 500ms
}

; Get the most recent journal file
GetLatestJournalFile() {
    global JournalDir
    
    latestFile := ""
    latestTime := 0
    
    Loop Files, JournalDir "Journal.*.log"
    {
        fileTime := FileGetTime(A_LoopFileFullPath, "M")
        if (fileTime > latestTime) {
            latestTime := fileTime
            latestFile := A_LoopFileFullPath
        }
    }
    
    return latestFile
}

; Check journal for new events
CheckJournalForEvents() {
    global LastJournalFile, LastJournalSize, AutoDockOnNoFireZone
    
    ; Get latest journal file
    currentJournal := GetLatestJournalFile()
    if (currentJournal == "")
        return
    
    ; Check if it's a new file
    if (currentJournal != LastJournalFile) {
        LastJournalFile := currentJournal
        try LastJournalSize := FileGetSize(currentJournal)
        return
    }
    
    ; Check if file has grown
    try currentSize := FileGetSize(currentJournal)
    catch
        return
        
    if (currentSize <= LastJournalSize)
        return
    
    ; Read new content
    try {
        file := FileOpen(currentJournal, "r")
        if (!file)
            return
        
        file.Seek(LastJournalSize)
        newContent := file.Read()
        file.Close()
        
        LastJournalSize := currentSize
        
        ; Process new lines
        Loop Parse, newContent, "`n", "`r"
        {
            if (A_LoopField == "")
                continue
            
            ProcessJournalEvent(A_LoopField)
        }
    }
}

; Process individual journal event
ProcessJournalEvent(jsonLine) {
    global AutoDockOnNoFireZone
    
    ; Check for no-fire zone entry (ReceiveText event with $STATION_NoFireZone_entered)
    if (InStr(jsonLine, '"event":"ReceiveText"') && InStr(jsonLine, '$STATION_NoFireZone_entered')) {
        ; Extract station name from the "From" field
        stationName := ""
        if RegExMatch(jsonLine, '"From":"([^"]+)"', &match)
            stationName := match[1]
        
        ; Set no-fire zone flag
        global InNoFireZone := true
        global NoFireZoneStation := stationName
        
        if (!AutoDockOnNoFireZone)
            return
        
        ; Show notification
        ToolTip "AUTO-DOCK: Approaching " stationName "`nRequesting docking..."
        SetTimer () => ToolTip(), -5000
        
        ; Wait briefly then execute
        Sleep 100
        
        ; Request docking using simplified sequence
        ; This works when contact is selected and External panel is not open
        ; Sequence from config file
        if ActivateElite() {
            Sleep 100
            
            ; Get auto-docking sequence from config
            global Config
            if (Config.Has("auto_docking") && Config["auto_docking"].Has("sequence")) {
                dockSeq := Config["auto_docking"]["sequence"]
                
                ; Convert array to variadic arguments
                args := []
                for key in dockSeq {
                    args.Push(key)
                }
                
                ; Use SendKey.ahk for reliable key sending
                SendKey(args*)
            }
        }
    }
    
    ; Check for no-fire zone exit (ReceiveText event with $STATION_NoFireZone_exited)
    if (InStr(jsonLine, '"event":"ReceiveText"') && InStr(jsonLine, '$STATION_NoFireZone_exited')) {
        global InNoFireZone := false
        global NoFireZoneStation := ""
    }
    
    ; Check for DockingGranted event
    if (InStr(jsonLine, '"event":"DockingGranted"')) {
        ; Extract landing pad
        landingPad := ""
        if RegExMatch(jsonLine, '"LandingPad":([0-9]+)', &match)
            landingPad := match[1]
        
        ; Docking request succeeded - panel was on Contacts tab
        global LeftPanelTab := 2
        
        ToolTip "DOCKING GRANTED - Pad " landingPad
        SetTimer () => ToolTip(), -3000
    }
    
    ; Check for Docked event (clear no-fire zone)
    if (InStr(jsonLine, '"event":"Docked"')) {
        global InNoFireZone := false
        global NoFireZoneStation := ""
    }
    
    ; Check for FSDJump event (clear no-fire zone)
    if (InStr(jsonLine, '"event":"FSDJump"')) {
        global InNoFireZone := false
        global NoFireZoneStation := ""
    }
    
    ; Check for SupercruiseEntry event (clear no-fire zone)
    if (InStr(jsonLine, '"event":"SupercruiseEntry"')) {
        global InNoFireZone := false
        global NoFireZoneStation := ""
    }
    
    ; Check for SupercruiseExit event (panel resets to Navigation)
    if (InStr(jsonLine, '"event":"SupercruiseExit"')) {
        global LeftPanelTab := 0  ; Panel resets to Navigation tab
    }
    
    ; Check for DockingDenied event
    if (InStr(jsonLine, '"event":"DockingDenied"')) {
        ; Extract reason
        reason := ""
        if RegExMatch(jsonLine, '"Reason":"([^"]+)"', &match)
            reason := match[1]
        
        ; Docking request denied - panel was on Contacts tab
        global LeftPanelTab := 2
        
        ToolTip "DOCKING DENIED: " reason
        SetTimer () => ToolTip(), -5000
    }
}

; Update Elite Dangerous status from Status.json
UpdateEliteStatus() {
    global StatusFile, EliteStatus
    
    ; Check if file exists
    if !FileExist(StatusFile) {
        EliteStatus := Map()
        UpdateStatusDisplay()
        return
    }
    
    ; Read the file
    try {
        jsonText := FileRead(StatusFile)
        
        ; Parse JSON
        EliteStatus := JSON_Parse(jsonText)
        
        ; Check for auto-honk condition
        CheckAutoHonk()
        
        ; Update display
        UpdateStatusDisplay()
    }
}

; Check for FSD jump completion and perform auto-honk
CheckAutoHonk() {
    global EliteStatus, WasInFSDJump, AutoHonkEnabled, DiscoveryScannerFireGroup, AutoHonkFireKey, AutoHonkHoldDuration
    
    if (!AutoHonkEnabled)
        return
    
    if (!EliteStatus.Has("Flags"))
        return
    
    flags := EliteStatus["Flags"]
    
    ; Check if currently in FSD jump
    inFSDJump := CheckFlag(flags, BIT_FSD_JUMP)
    inSupercruise := CheckFlag(flags, BIT_SUPERCRUISE)
    fsdCooldown := CheckFlag(flags, BIT_FSD_COOLDOWN)
    
    ; Detect transition: was in jump, now not in jump
    if (WasInFSDJump && !inFSDJump) {
        ; Jump completed - check if we're in supercruise or FSD is cooling down
        if (inSupercruise || fsdCooldown) {
            ; Wait a moment for the game to stabilize after jump
            Sleep 1000
            
            ; Get current fire group from Status.json
            currentFireGroup := EliteStatus.Has("FireGroup") ? EliteStatus["FireGroup"] : 0
            
            ; Check if we're in Analysis mode
            isAnalysisMode := CheckFlag(flags, BIT_HUD_ANALYSIS_MODE)
            
            ; Activate Elite window
            if (ActivateElite()) {
                ; Switch to Analysis mode if not already there
                if (!isAnalysisMode) {
                    Send "{LCtrl down}{LAlt down}i{LAlt up}{LCtrl up}"
                    Sleep 300  ; Wait for mode switch
                }
                
                ; Calculate how many presses needed to reach Discovery Scanner fire group
                ; Assume cycling wraps around (if current > target, we cycle forward)
                if (currentFireGroup != DiscoveryScannerFireGroup) {
                    presses := DiscoveryScannerFireGroup - currentFireGroup
                    
                    ; If negative, we need to wrap around
                    ; We don't know total fire groups, so just cycle forward
                    if (presses < 0) {
                        ; Just keep pressing N until we reach the target
                        ; Max 10 fire groups safety limit
                        presses := presses + 10
                    }
                    
                    ; Cycle to Discovery Scanner fire group
                    Loop presses {
                        Send "n"
                        Sleep 100
                    }
                }
                
                ; Get the configured fire key binding and hold it
                global Config
                fireKeyBinding := Config.Has("keybindings") && Config["keybindings"].Has(AutoHonkFireKey) ? Config["keybindings"][AutoHonkFireKey] : "lctrl+numpad_1"
                
                ; Use SendKey utility to hold the fire button
                SendKey("hold=" String(AutoHonkHoldDuration), fireKeyBinding)
                
                ; Cycle back to original fire group
                if (currentFireGroup != DiscoveryScannerFireGroup) {
                    ; Calculate return presses
                    returnPresses := currentFireGroup - DiscoveryScannerFireGroup
                    if (returnPresses < 0) {
                        returnPresses := returnPresses + 10
                    }
                    
                    Sleep 200
                    Loop returnPresses {
                        Send "n"
                        Sleep 100
                    }
                }
                
                ; Switch back to Combat mode if we started there
                if (!isAnalysisMode) {
                    Sleep 200
                    Send "{LCtrl down}{LAlt down}i{LAlt up}{LCtrl up}"
                }
                
                ToolTip "Discovery Scanner Activated (Fire Group " Chr(65 + DiscoveryScannerFireGroup) ")"
                SetTimer () => ToolTip(), -2000
            }
        }
    }
    
    ; Update tracking variable
    WasInFSDJump := inFSDJump
}

; Create status display GUI
CreateStatusGUI() {
    global StatusGUIX, StatusGUIY, StatusGui, StatusGUIWidth, StatusGUIHeight

    ; Click-through + no-activate overlay so it doesn't block mouse interactions (e.g., Galaxy Map).
    ; WS_EX_TRANSPARENT (0x20) + WS_EX_NOACTIVATE (0x08000000)
    StatusGui := Gui("+AlwaysOnTop +ToolWindow -Caption +E0x20 +E0x08000000", "Elite Status")
    StatusGui.BackColor := "000000"
    StatusGui.SetFont("s9", "Consolas")
    
    ; Add individual text controls for each status line with ability to change colors
    StatusGui.Add("Text", "vTitle cCCCCCC w" StatusGUIWidth, "═══ ELITE DANGEROUS MONITOR ═══")
    StatusGui.Add("Text", "vStatus cYellow w" StatusGUIWidth, "Status: Waiting...")
    StatusGui.Add("Text", "vLandingGear cLime w" StatusGUIWidth, "Landing Gear:  UP")
    StatusGui.Add("Text", "vHardpoints cLime w" StatusGUIWidth, "Hardpoints:    RETRACTED")
    StatusGui.Add("Text", "vCargoScoop cLime w" StatusGUIWidth, "Cargo Scoop:   RETRACTED")
    StatusGui.Add("Text", "vLights cLime w" StatusGUIWidth, "Lights:        OFF")
    StatusGui.Add("Text", "vSilentRunning cLime w" StatusGUIWidth, "Silent Running:OFF")
    StatusGui.Add("Text", "vHudMode cLime w" StatusGUIWidth, "HUD Mode:      COMBAT")
    StatusGui.Add("Text", "vSupercruise cLime w" StatusGUIWidth, "Supercruise:   NO")
    StatusGui.Add("Text", "vFSD cLime w" StatusGUIWidth, "FSD:           ---")
    StatusGui.Add("Text", "vFSDJump cLime w" StatusGUIWidth, "Hyperspace:    NO")
    StatusGui.Add("Text", "vDocked cLime w" StatusGUIWidth, "Docked:        NO")
    StatusGui.Add("Text", "vLanded cLime w" StatusGUIWidth, "Landed:        NO")
    StatusGui.Add("Text", "vShields cLime w" StatusGUIWidth, "Shields:       UP")
    StatusGui.Add("Text", "vNoFireZone cLime w" StatusGUIWidth, "No-Fire Zone:  NO")
    StatusGui.Add("Text", "vFuel cLime w" StatusGUIWidth, "Fuel:          ---")
    StatusGui.Add("Text", "vCargo cLime w" StatusGUIWidth, "Cargo:         0/0")
    StatusGui.Add("Text", "vFiregroup cLime w" StatusGUIWidth, "Firegroup:     ---")
    StatusGui.Add("Text", "vTemperature cLime w" StatusGUIWidth, "Temperature:   NORMAL")
    StatusGui.Add("Text", "vLocation cCCCCCC w" StatusGUIWidth, "")
    StatusGui.Add("Text", "vDestination cCCCCCC w" StatusGUIWidth, "")
    StatusGui.Add("Text", "vCredits cCCCCCC w" StatusGUIWidth, "")
    
    ; Show GUI with width and height (if height is 0, auto-size)
    if (StatusGUIHeight > 0)
        StatusGui.Show("x" StatusGUIX " y" StatusGUIY " w" StatusGUIWidth " h" StatusGUIHeight " NoActivate")
    else
        StatusGui.Show("x" StatusGUIX " y" StatusGUIY " NoActivate")
    
    ; Make GUI semi-transparent
    global StatusGUITransparency
    WinSetTransparent StatusGUITransparency, StatusGui
}

GetMonitorIndexFromPoint(x, y) {
    count := MonitorGetCount()
    Loop count {
        MonitorGetWorkArea(A_Index, &l, &t, &r, &b)
        if (x >= l && x < r && y >= t && y < b)
            return A_Index
    }
    return 1
}

CycleStatusGuiMonitor() {
    global StatusGui

    if !(StatusGui && StatusGui.Hwnd)
        return

    ; Use current window position to determine which monitor it's on.
    WinGetPos(&x, &y, &w, &h, "ahk_id " StatusGui.Hwnd)
    cx := x + Floor(w / 2)
    cy := y + Floor(h / 2)

    current := GetMonitorIndexFromPoint(cx, cy)
    count := MonitorGetCount()
    next := (current >= count) ? 1 : (current + 1)

    MonitorGetWorkArea(current, &cl, &ct, &cr, &cb)
    MonitorGetWorkArea(next, &nl, &nt, &nr, &nb)

    offsetX := x - cl
    offsetY := y - ct

    newX := nl + offsetX
    newY := nt + offsetY

    ; Clamp inside the target monitor work area.
    if (newX + w > nr)
        newX := nr - w
    if (newY + h > nb)
        newY := nb - h
    if (newX < nl)
        newX := nl
    if (newY < nt)
        newY := nt

    WinMove(newX, newY, , , "ahk_id " StatusGui.Hwnd)
}

; Update status display with current data
UpdateStatusDisplay() {
    global EliteStatus, StatusGui
    
    if (!EliteStatus.Has("Flags")) {
        StatusGui["Status"].Value := "Status: Game not running"
        StatusGui["Status"].Opt("cRed")
        return
    }
    
    ; Game is running
    StatusGui["Status"].Value := "Status: Connected"
    StatusGui["Status"].Opt("cLime")
    
    flags := EliteStatus["Flags"]
    
    ; Check each important status flag and determine colors
    ; RED = dangerous/negative state, GREEN = safe/positive state
    
    ; Landing Gear - DOWN is safer (green) when landing, UP is normal (green) in space
    landingGearDown := CheckFlag(flags, BIT_LANDING_GEAR)
    landingGearText := landingGearDown ? "DOWN" : "UP"
    landingGearColor := landingGearDown ? "Lime" : "CCCCCC"
    
    ; Hardpoints - DEPLOYED is combat ready (red/warning), RETRACTED is safe (green)
    hardpointsDeployed := CheckFlag(flags, BIT_HARDPOINTS)
    hardpointsText := hardpointsDeployed ? "DEPLOYED" : "RETRACTED"
    hardpointsColor := hardpointsDeployed ? "Red" : "Lime"
    
    ; Cargo Scoop - DEPLOYED is vulnerable (yellow/warning), RETRACTED is safe (green)
    cargoScoopDeployed := CheckFlag(flags, BIT_CARGO_SCOOP)
    cargoScoopText := cargoScoopDeployed ? "DEPLOYED" : "RETRACTED"
    cargoScoopColor := cargoScoopDeployed ? "Yellow" : "Lime"
    
    ; Lights - ON or OFF (neutral, white)
    lightsOn := CheckFlag(flags, BIT_LIGHTS)
    lightsText := lightsOn ? "ON" : "OFF"
    lightsColor := "CCCCCC"
    
    ; Silent Running - ACTIVE is risky (red), OFF is safe (green)
    silentRunningActive := CheckFlag(flags, BIT_SILENT_RUNNING)
    silentRunningText := silentRunningActive ? "ACTIVE" : "OFF"
    silentRunningColor := silentRunningActive ? "Red" : "Lime"
    
    ; HUD Mode - ANALYSIS or COMBAT (neutral info)
    hudAnalysis := CheckFlag(flags, BIT_HUD_ANALYSIS_MODE)
    hudModeText := hudAnalysis ? "ANALYSIS" : "COMBAT"
    hudModeColor := hudAnalysis ? "Aqua" : "Yellow"
    
    ; Supercruise - YES when in supercruise (good, green)
    supercruiseActive := CheckFlag(flags, BIT_SUPERCRUISE)
    supercruiseText := supercruiseActive ? "YES" : "NO"
    supercruiseColor := supercruiseActive ? "Lime" : "CCCCCC"
    
    ; FSD Charging - CHARGING is good (green), idle is neutral
    fsdCharging := CheckFlag(flags, BIT_FSD_CHARGING)
    fsdText := fsdCharging ? "CHARGING" : "---"
    fsdColor := fsdCharging ? "Lime" : "CCCCCC"
    
    ; FSD Jump - In hyperspace (cyan)
    fsdJump := CheckFlag(flags, BIT_FSD_JUMP)
    fsdJumpText := fsdJump ? "JUMPING" : "NO"
    fsdJumpColor := fsdJump ? "Cyan" : "CCCCCC"
    
    ; Docked - YES is safe (green)
    dockedActive := CheckFlag(flags, BIT_DOCKED)
    dockedText := dockedActive ? "YES" : "NO"
    dockedColor := dockedActive ? "Lime" : "CCCCCC"
    
    ; Landed - YES is safe (green)
    landedActive := CheckFlag(flags, BIT_LANDED)
    landedText := landedActive ? "YES" : "NO"
    landedColor := landedActive ? "Lime" : "CCCCCC"
    
    ; Shields - UP is safe (green), DOWN is dangerous (red)
    shieldsUp := CheckFlag(flags, BIT_SHIELDS_UP)
    shieldsText := shieldsUp ? "UP" : "DOWN"
    shieldsColor := shieldsUp ? "Lime" : "Red"
    
    ; Update each control with color and text
    StatusGui["LandingGear"].Value := "Landing Gear:  " Format("{:-12s}", landingGearText)
    StatusGui["LandingGear"].Opt("c" landingGearColor)
    
    StatusGui["Hardpoints"].Value := "Hardpoints:    " Format("{:-12s}", hardpointsText)
    StatusGui["Hardpoints"].Opt("c" hardpointsColor)
    
    StatusGui["CargoScoop"].Value := "Cargo Scoop:   " Format("{:-12s}", cargoScoopText)
    StatusGui["CargoScoop"].Opt("c" cargoScoopColor)
    
    StatusGui["Lights"].Value := "Lights:        " Format("{:-12s}", lightsText)
    StatusGui["Lights"].Opt("c" lightsColor)
    
    StatusGui["SilentRunning"].Value := "Silent Running:" Format("{:-12s}", silentRunningText)
    StatusGui["SilentRunning"].Opt("c" silentRunningColor)
    
    StatusGui["HudMode"].Value := "HUD Mode:      " Format("{:-12s}", hudModeText)
    StatusGui["HudMode"].Opt("c" hudModeColor)
    
    StatusGui["Supercruise"].Value := "Supercruise:   " Format("{:-12s}", supercruiseText)
    StatusGui["Supercruise"].Opt("c" supercruiseColor)
    
    StatusGui["FSD"].Value := "FSD:           " Format("{:-12s}", fsdText)
    StatusGui["FSD"].Opt("c" fsdColor)
    
    StatusGui["FSDJump"].Value := "Hyperspace:    " Format("{:-12s}", fsdJumpText)
    StatusGui["FSDJump"].Opt("c" fsdJumpColor)
    
    StatusGui["Docked"].Value := "Docked:        " Format("{:-12s}", dockedText)
    StatusGui["Docked"].Opt("c" dockedColor)
    
    StatusGui["Landed"].Value := "Landed:        " Format("{:-12s}", landedText)
    StatusGui["Landed"].Opt("c" landedColor)
    
    StatusGui["Shields"].Value := "Shields:       " Format("{:-12s}", shieldsText)
    StatusGui["Shields"].Opt("c" shieldsColor)
    
    ; No-Fire Zone - Within 7.5km of station (yellow warning)
    noFireZoneActive := InNoFireZone
    noFireZoneText := noFireZoneActive ? "YES (7.5km)" : "NO"
    noFireZoneColor := noFireZoneActive ? "Yellow" : "CCCCCC"
    
    StatusGui["NoFireZone"].Value := "No-Fire Zone:  " Format("{:-12s}", noFireZoneText)
    StatusGui["NoFireZone"].Opt("c" noFireZoneColor)
    
    ; Fuel Level - Show main/reservoir with percentage
    fuelText := "---"
    fuelColor := "CCCCCC"
    if (EliteStatus.Has("Fuel") && EliteStatus["Fuel"].Has("FuelMain")) {
        fuelMain := EliteStatus["Fuel"]["FuelMain"]
        fuelRes := EliteStatus["Fuel"].Has("FuelReservoir") ? EliteStatus["Fuel"]["FuelReservoir"] : 0
        fuelText := Format("{:.1f}t", fuelMain)
        
        ; Color coding: Green > 50%, Yellow 25-50%, Red < 25%
        fuelPercent := CheckFlag(flags, BIT_LOW_FUEL) ? 20 : 100  ; Approximate based on low fuel flag
        if (CheckFlag(flags, BIT_LOW_FUEL))
            fuelColor := "Red"
        else
            fuelColor := "Lime"
    }
    StatusGui["Fuel"].Value := "Fuel:          " Format("{:-12s}", fuelText)
    StatusGui["Fuel"].Opt("c" fuelColor)
    
    ; Cargo Count
    cargoText := "---"
    cargoColor := "CCCCCC"
    if (EliteStatus.Has("Cargo")) {
        cargoCount := EliteStatus["Cargo"]
        cargoText := String(cargoCount)
        cargoColor := "Lime"
    }
    StatusGui["Cargo"].Value := "Cargo:         " Format("{:-12s}", cargoText)
    StatusGui["Cargo"].Opt("c" cargoColor)
    
    ; Firegroup
    firegroupText := "---"
    firegroupColor := "CCCCCC"
    if (EliteStatus.Has("FireGroup")) {
        firegroupNum := EliteStatus["FireGroup"]  ; 0-indexed (0=A, 1=B, 2=C, etc.)
        firegroupText := Chr(65 + firegroupNum)  ; Convert to letter (A, B, C, D...)
        firegroupColor := "Lime"
    }
    StatusGui["Firegroup"].Value := "Firegroup:     " Format("{:-12s}", firegroupText)
    StatusGui["Firegroup"].Opt("c" firegroupColor)
    
    ; Temperature - Check Flags2 for temperature states
    tempText := "NORMAL"
    tempColor := "Lime"
    if (EliteStatus.Has("Flags2")) {
        flags2 := EliteStatus["Flags2"]
        if (CheckFlag(flags2, BIT2_VERY_HOT)) {
            tempText := "VERY HOT"
            tempColor := "Red"
        } else if (CheckFlag(flags2, BIT2_HOT)) {
            tempText := "HOT"
            tempColor := "Yellow"
        } else if (CheckFlag(flags2, BIT2_VERY_COLD)) {
            tempText := "VERY COLD"
            tempColor := "Cyan"
        } else if (CheckFlag(flags2, BIT2_COLD)) {
            tempText := "COLD"
            tempColor := "Aqua"
        }
    }
    ; Also check overheating flag from Flags
    if (CheckFlag(flags, BIT_OVERHEATING)) {
        tempText := "OVERHEATING"
        tempColor := "Red"
    }
    StatusGui["Temperature"].Value := "Temperature:   " Format("{:-12s}", tempText)
    StatusGui["Temperature"].Opt("c" tempColor)
    
    ; Get destination info if available
    destName := ""
    if (EliteStatus.Has("Destination") && EliteStatus["Destination"].Has("Name"))
        destName := EliteStatus["Destination"]["Name"]
    
    ; Get body name if available
    bodyName := EliteStatus.Has("BodyName") ? EliteStatus["BodyName"] : ""
    
    ; Update optional info sections
    if (bodyName != "") {
        StatusGui["Location"].Value := "Location: " bodyName
        StatusGui["Location"].Visible := true
    } else {
        StatusGui["Location"].Visible := false
    }
    
    if (destName != "") {
        ; Truncate long destination names
        if (StrLen(destName) > 30)
            destName := SubStr(destName, 1, 27) "..."
        StatusGui["Destination"].Value := "Destination: " destName
        StatusGui["Destination"].Visible := true
    } else {
        StatusGui["Destination"].Visible := false
    }
    
    ; Hide credits display
    StatusGui["Credits"].Visible := false
}

; Format number with commas
FormatNumber(num) {
    ; Convert to string
    str := String(Floor(num))
    
    ; Add commas
    result := ""
    len := StrLen(str)
    
    Loop len {
        pos := len - A_Index + 1
        result := SubStr(str, pos, 1) result
        
        ; Add comma every 3 digits (except at the beginning)
        if (Mod(len - pos, 3) == 2 && pos > 1)
            result := "," result
    }
    
    return result
}

; ==============================================================================
; HOTKEY FUNCTIONS
; ==============================================================================

; Get keybinding from config
GetKey(bindingName) {
    global Config
    if (Config.Has("keybindings") && Config["keybindings"].Has(bindingName))
        return Config["keybindings"][bindingName]
    return ""
}

; Execute a keybinding action
ExecuteBinding(bindingName) {
    key := GetKey(bindingName)
    if (key != "" && ActivateElite())
        SendKey(key)
}

; ==============================================================================
; LANDING GEAR
; ==============================================================================
; Hotkey: Numpad0 (works globally, activates Elite first)
Numpad0::
{
    ExecuteBinding("landing_gear")
}

; ==============================================================================
; GALAXY MAP
; ==============================================================================
; Hotkey: Numpad1
Numpad1::
{
    ExecuteBinding("galaxy_map")
}

; ==============================================================================
; SYSTEM MAP
; ==============================================================================
; Hotkey: Numpad2
Numpad2::
{
    ExecuteBinding("system_map")
}

; ==============================================================================
; PLAYER HUD MODE TOGGLE
; ==============================================================================
; Hotkey: Numpad7
Numpad7::
{
    ExecuteBinding("player_hud_mode_toggle")
}

; ==============================================================================
; CARGO SCOOP
; ==============================================================================
; Hotkey: Numpad3
Numpad3::
{
    ExecuteBinding("cargo_scoop")
}

; ==============================================================================
; QUICK COMMS
; ==============================================================================
; Hotkey: Numpad4
Numpad4::
{
    ExecuteBinding("quick_comms")
}

; ==============================================================================
; RECALL/DISMISS SHIP
; ==============================================================================
; Hotkey: Numpad5
Numpad5::
{
    ExecuteBinding("recall_dismiss_ship")
}

; ==============================================================================
; SUPERCRUISE
; ==============================================================================
; Hotkey: Numpad6
Numpad6::
{
    ExecuteBinding("supercruise")
}

; ==============================================================================
; FULL SPECTRUM SCANNER (FSS)
; ==============================================================================
; Hotkey: Numpad8
Numpad8::
{
    ExecuteBinding("fss_enter")
}

; ==============================================================================
; HOTKEY TO TOGGLE STATUS DISPLAY
; ==============================================================================
; Press Numpad Dot (.) to show/hide status display
NumpadDot::
{
    global ShowStatusGUI, StatusGui
    ShowStatusGUI := !ShowStatusGUI
    if (ShowStatusGUI)
        StatusGui.Show("NoActivate")
    else
        StatusGui.Hide()
}

; Press Ctrl+Alt+Shift+M to move the status overlay to the next monitor
^!+m::
{
    global ShowStatusGUI
    CycleStatusGuiMonitor()
    if (ShowStatusGUI)
        StatusGui.Show("NoActivate")
}

; Press Numpad Enter to toggle auto-docking feature
NumpadEnter::
{
    global AutoDockOnNoFireZone
    AutoDockOnNoFireZone := !AutoDockOnNoFireZone
    
    if (AutoDockOnNoFireZone)
        ToolTip "AUTO-DOCK: ENABLED`n(Will auto-request docking near stations)"
    else
        ToolTip "AUTO-DOCK: DISABLED"
    
    SetTimer () => ToolTip(), -2000
}

; Press Numpad Div (/) to toggle auto-honk after FSD jump
NumpadDiv::
{
    global AutoHonkEnabled
    AutoHonkEnabled := !AutoHonkEnabled
    
    if (AutoHonkEnabled)
        ToolTip "AUTO-HONK: ENABLED`n(Discovery Scanner will fire after jumps)"
    else
        ToolTip "AUTO-HONK: DISABLED"
    
    SetTimer () => ToolTip(), -2000
}

; Press Ctrl+Shift+Numpad0 to exit the script
^+Numpad0::
{
    ; Show confirmation
    result := MsgBox("Exit Elite Dangerous AutoHotkey Script?", "Confirm Exit", "YesNo Icon?")
    if (result = "Yes")
        ExitApp
}

; ==============================================================================
; RELOAD CONFIGURATION
; ==============================================================================
; Press Ctrl+Alt+R to reload configuration file
^!r::
{
    ReloadConfig()
}

; ==============================================================================
; INITIALIZATION
; ==============================================================================
; Start status monitoring when script loads
InitStatusMonitoring()

; ==============================================================================
; END OF SCRIPT
; ==============================================================================
