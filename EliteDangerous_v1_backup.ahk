; ==============================================================================
; Elite Dangerous AutoHotkey Script
; ==============================================================================
; This script provides custom hotkeys for Elite Dangerous functions
; Includes real-time status monitoring from Status.json
; Compatible with G.Skill WigiDesk device
; ==============================================================================

#NoEnv
#SingleInstance Force
SendMode Input
SetWorkingDir %A_ScriptDir%

; Include JSON parser
#Include JSON.ahk

; ==============================================================================
; GLOBAL VARIABLES
; ==============================================================================
global StatusFile := A_UserProfile . "\Saved Games\Frontier Developments\Elite Dangerous\Status.json"
global JournalDir := A_UserProfile . "\Saved Games\Frontier Developments\Elite Dangerous\"
global EliteStatus := {}
global StatusCheckInterval := 200  ; Check status every 200ms
global LastJournalFile := ""
global LastJournalSize := 0
global AutoDockOnNoFireZone := true  ; Enable/disable auto-docking

; Status flag bits
global BIT_DOCKED := 0
global BIT_LANDED := 1
global BIT_LANDING_GEAR := 2
global BIT_HARDPOINTS := 3
global BIT_FLIGHT_ASSIST_OFF := 4
global BIT_CARGO_SCOOP := 5
global BIT_LIGHTS := 6
global BIT_SUPERCRUISE := 7
global BIT_FSD_CHARGING := 8
global BIT_FSD_COOLDOWN := 9
global BIT_LOW_FUEL := 10
global BIT_OVERHEATING := 11
global BIT_HAS_LAT_LONG := 12
global BIT_IN_DANGER := 13
global BIT_INTERDICTED := 14
global BIT_IN_SHIP := 15
global BIT_IN_FIGHTER := 16
global BIT_IN_SRV := 17
global BIT_HUD_ANALYSIS_MODE := 18
global BIT_NIGHT_VISION := 19
global BIT_FSD_MASS_LOCKED := 21
global BIT_FSD_HYPERSPACE := 22
global BIT_SCOOPING_FUEL := 24
global BIT_SILENT_RUNNING := 25
global BIT_SHIELDS_UP := 27

; GUI Variables
global ShowStatusGUI := true
global StatusGUIX := 10
global StatusGUIY := 10

; Elite Dangerous window detection and activation
ActivateElite() {
    ; Try to activate Elite Dangerous window
    IfWinExist, ahk_exe EliteDangerous64.exe
    {
        WinActivate, ahk_exe EliteDangerous64.exe
        Sleep, 50  ; Brief delay to ensure window is active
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
    
    ; Start monitoring timer
    SetTimer, UpdateEliteStatus, %StatusCheckInterval%
    SetTimer, CheckJournalForEvents, 500  ; Check journal every 500ms
}

; Get the most recent journal file
GetLatestJournalFile() {
    global JournalDir
    
    latestFile := ""
    latestTime := 0
    
    Loop, Files, %JournalDir%Journal.*.log
    {
        FileGetTime, fileTime, %A_LoopFileFullPath%, M
        if (fileTime > latestTime) {
            latestTime := fileTime
            latestFile := A_LoopFileFullPath
        }
    }
    
    return latestFile
}

; Check journal for new events
CheckJournalForEvents:
    global LastJournalFile, LastJournalSize, AutoDockOnNoFireZone
    
    ; Get latest journal file
    currentJournal := GetLatestJournalFile()
    if (currentJournal == "")
        return
    
    ; Check if it's a new file
    if (currentJournal != LastJournalFile) {
        LastJournalFile := currentJournal
        FileGetSize, LastJournalSize, %currentJournal%
        return
    }
    
    ; Check if file has grown
    FileGetSize, currentSize, %currentJournal%
    if (currentSize <= LastJournalSize)
        return
    
    ; Read new content
    FileOpen, file, %currentJournal%, r
    if (!file)
        return
    
    file.Seek(LastJournalSize)
    newContent := file.Read()
    file.Close()
    
    LastJournalSize := currentSize
    
    ; Process new lines
    Loop, Parse, newContent, `n, `r
    {
        if (A_LoopField == "")
            continue
        
        ProcessJournalEvent(A_LoopField)
    }
    return

; Process individual journal event
ProcessJournalEvent(jsonLine) {
    global AutoDockOnNoFireZone
    
    ; Check for ApproachStation event (entering no-fire zone)
    if (InStr(jsonLine, """event"":""ApproachStation""")) {
        if (!AutoDockOnNoFireZone)
            return
        
        ; Extract station name for display
        stationName := ""
        if RegExMatch(jsonLine, """StationName"":""([^""]+)""", match)
            stationName := match1
        
        ; Show notification
        ToolTip, AUTO-DOCK: Approaching %stationName%`nRequesting docking...`nThrottle set to 0
        SetTimer, RemoveToolTip, 3000
        
        ; Wait briefly then execute
        Sleep, 100
        
        ; Request docking (LAlt+R)
        if ActivateElite() {
            Sleep, 100
            Send {LAlt down}r{LAlt up}
            Sleep, 200
            ; Set throttle to 0
            Send {BackSpace}  ; Default throttle zero key
        }
    }
    
    ; Check for DockingGranted event
    if (InStr(jsonLine, """event"":""DockingGranted""")) {
        ; Extract landing pad
        landingPad := ""
        if RegExMatch(jsonLine, """LandingPad"":([0-9]+)", match)
            landingPad := match1
        
        ToolTip, DOCKING GRANTED - Pad %landingPad%
        SetTimer, RemoveToolTip, 3000
    }
    
    ; Check for DockingDenied event
    if (InStr(jsonLine, """event"":""DockingDenied""")) {
        ; Extract reason
        reason := ""
        if RegExMatch(jsonLine, """Reason"":""([^""]+)""", match)
            reason := match1
        
        ToolTip, DOCKING DENIED: %reason%
        SetTimer, RemoveToolTip, 5000
    }
}

; Update Elite Dangerous status from Status.json
UpdateEliteStatus:
    global StatusFile, EliteStatus
    
    ; Check if file exists
    if !FileExist(StatusFile) {
        EliteStatus := {}
        UpdateStatusDisplay()
        return
    }
    
    ; Read the file
    FileRead, jsonText, %StatusFile%
    if (ErrorLevel) {
        return
    }
    
    ; Parse JSON
    EliteStatus := JSON_Parse(jsonText)
    
    ; Update display
    UpdateStatusDisplay()
    return

; Create status display GUI
CreateStatusGUI() {
    global StatusGUIX, StatusGUIY
    
    Gui, Status:New, +AlwaysOnTop +ToolWindow -Caption +LastFound
    Gui, Status:Color, 000000
    Gui, Status:Font, s9 cLime, Consolas
    
    Gui, Status:Add, Text, vStatusText w320 h260, Waiting for Elite Dangerous...
    
    Gui, Status:Show, x%StatusGUIX% y%StatusGUIY% NoActivate, Elite Status
    
    ; Make GUI semi-transparent
    WinSet, Transparent, 220
}

; Update status display with current data
UpdateStatusDisplay() {
    global EliteStatus
    
    if (!EliteStatus.Flags && EliteStatus.Flags != 0) {
        GuiControl, Status:, StatusText, Elite Dangerous not running`nor Status.json not found
        return
    }
    
    flags := EliteStatus.Flags
    
    ; Check each important status flag
    landingGear := CheckFlag(flags, BIT_LANDING_GEAR) ? "DOWN" : "UP"
    hardpoints := CheckFlag(flags, BIT_HARDPOINTS) ? "DEPLOYED" : "RETRACTED"
    cargoScoop := CheckFlag(flags, BIT_CARGO_SCOOP) ? "DEPLOYED" : "RETRACTED"
    lights := CheckFlag(flags, BIT_LIGHTS) ? "ON" : "OFF"
    silentRunning := CheckFlag(flags, BIT_SILENT_RUNNING) ? "ACTIVE" : "OFF"
    supercruise := CheckFlag(flags, BIT_SUPERCRUISE) ? "YES" : "NO"
    docked := CheckFlag(flags, BIT_DOCKED) ? "YES" : "NO"
    landed := CheckFlag(flags, BIT_LANDED) ? "YES" : "NO"
    shields := CheckFlag(flags, BIT_SHIELDS_UP) ? "UP" : "DOWN"
    fsdCharging := CheckFlag(flags, BIT_FSD_CHARGING) ? "CHARGING" : "---"
    hudMode := CheckFlag(flags, BIT_HUD_ANALYSIS_MODE) ? "ANALYSIS" : "COMBAT"
    
    ; Get destination info if available
    destName := ""
    if (EliteStatus.Destination && EliteStatus.Destination.Name)
        destName := EliteStatus.Destination.Name
    
    ; Get body name if available
    bodyName := EliteStatus.BodyName ? EliteStatus.BodyName : "---"
    
    ; Get credits balance
    credits := ""
    if (EliteStatus.Balance)
        credits := FormatNumber(EliteStatus.Balance)
    
    ; Build display text
    displayText := ""
    displayText .= "╔════════════════════════════════╗`n"
    displayText .= "║  ELITE DANGEROUS STATUS       ║`n"
    displayText .= "╠════════════════════════════════╣`n"
    displayText .= "║ Landing Gear:  " . Format("{:-12s}", landingGear) . " ║`n"
    displayText .= "║ Hardpoints:    " . Format("{:-12s}", hardpoints) . " ║`n"
    displayText .= "║ Cargo Scoop:   " . Format("{:-12s}", cargoScoop) . " ║`n"
    displayText .= "║ Lights:        " . Format("{:-12s}", lights) . " ║`n"
    displayText .= "║ Silent Running:" . Format("{:-12s}", silentRunning) . " ║`n"
    displayText .= "║ HUD Mode:      " . Format("{:-12s}", hudMode) . " ║`n"
    displayText .= "╠════════════════════════════════╣`n"
    displayText .= "║ Supercruise:   " . Format("{:-12s}", supercruise) . " ║`n"
    displayText .= "║ FSD:           " . Format("{:-12s}", fsdCharging) . " ║`n"
    displayText .= "║ Docked:        " . Format("{:-12s}", docked) . " ║`n"
    displayText .= "║ Landed:        " . Format("{:-12s}", landed) . " ║`n"
    displayText .= "║ Shields:       " . Format("{:-12s}", shields) . " ║`n"
    
    ; Add location info
    if (bodyName != "---")
        displayText .= "╠════════════════════════════════╣`n║ Location: " . SubStr(bodyName . "                    ", 1, 20) . " ║`n"
    
    ; Add destination info if available
    if (destName != "") {
        displayText .= "╠════════════════════════════════╣`n"
        ; Truncate long destination names
        if (StrLen(destName) > 20)
            destName := SubStr(destName, 1, 17) . "..."
        displayText .= "║ Destination: " . SubStr(destName . "                  ", 1, 18) . " ║`n"
    }
    
    ; Add credits if available
    if (credits != "")
        displayText .= "╠════════════════════════════════╣`n║ Credits: " . SubStr(credits . " CR                    ", 1, 22) . " ║`n"
    
    displayText .= "╚════════════════════════════════╝"
    
    GuiControl, Status:, StatusText, %displayText%
}

; Format number with commas
FormatNumber(num) {
    ; Convert to string
    str := Floor(num)
    
    ; Add commas
    result := ""
    len := StrLen(str)
    
    Loop, %len% {
        pos := len - A_Index + 1
        result := SubStr(str, pos, 1) . result
        
        ; Add comma every 3 digits (except at the beginning)
        if (Mod(len - pos, 3) == 2 && pos > 1)
            result := "," . result
    }
    
    return result
}

; ==============================================================================
; LANDING GEAR
; ==============================================================================
; Original Keybind: Insert
; Hotkey: Numpad0 (works globally, activates Elite first)
Numpad0::
    if ActivateElite()
        Send {Insert}
    return

; ==============================================================================
; GALAXY MAP
; ==============================================================================
; Original Keybind: RAlt+G
; Hotkey: Numpad1
Numpad1::
    if ActivateElite()
        Send {RAlt down}g{RAlt up}
    return

; ==============================================================================
; SYSTEM MAP
; ==============================================================================
; Original Keybind: RAlt+M
; Hotkey: Numpad2
Numpad2::
    if ActivateElite()
        Send {RAlt down}m{RAlt up}
    return

; ==============================================================================
; SILENT RUNNING
; ==============================================================================
; WARNING: Silent Running is NOT bound in your keybinds file!
; You need to bind it in Elite Dangerous first before this will work
; Suggested: Bind it to Key_X in-game, then use Numpad3 here
; Hotkey: Numpad3 (currently sends 'X' - bind Silent Running to X in-game)
Numpad3::
    if ActivateElite() {
        Send x
        ToolTip, Silent Running (bind to X in-game)
        SetTimer, RemoveToolTip, 1000
    }
    return

; ==============================================================================
; HEATSINK
; ==============================================================================
; Original Keybind: V
; Hotkey: Numpad4
Numpad4::
    if ActivateElite()
        Send v
    return

; ==============================================================================
; CARGO SCOOP
; ==============================================================================
; Original Keybind: Home
; Hotkey: Numpad5
Numpad5::
    if ActivateElite()
        Send {Home}
    return

; ==============================================================================
; LIGHTS
; ==============================================================================
; Original Keybind: L
; Hotkey: Numpad6
Numpad6::
    if ActivateElite()
        Send l
    return

; ==============================================================================
; COMMS PANEL
; ==============================================================================
; Original Keybind: Enter
; Hotkey: Numpad7
Numpad7::
    if ActivateElite()
        Send {Enter}
    return

; ==============================================================================
; REQUEST DOCKING
; ==============================================================================
; Original Keybind: LAlt+R
; Hotkey: Numpad8
Numpad8::
    if ActivateElite()
        Send {LAlt down}r{LAlt up}
    return

; ==============================================================================
; SUPERCRUISE
; ==============================================================================
; Original Keybind: LAlt+J
; Hotkey: Numpad9
; NOTE: Supercruise Assist is a module, not a keybind - install it on your ship
Numpad9::
    if ActivateElite()
        Send {LAlt down}j{LAlt up}
    return

; ==============================================================================
; DEPLOY HARDPOINTS
; ==============================================================================
; Original Keybind: U
; Hotkey: NumpadAdd (+)
NumpadAdd::
    if ActivateElite()
        Send u
    return

; ==============================================================================
; COMBAT/ANALYSIS MODE TOGGLE
; ==============================================================================
; Original Keybind: LCtrl+LAlt+I
; Hotkey: NumpadSub (-)
NumpadSub::
    if ActivateElite()
        Send {LCtrl down}{LAlt down}i{LAlt up}{LCtrl up}
    return

; ==============================================================================
; FULL SPECTRUM SCANNER (FSS)
; ==============================================================================
; Original Keybind: LCtrl+RAlt+S
; Hotkey: NumpadMult (*)
NumpadMult::
    if ActivateElite()
        Send {LCtrl down}{RAlt down}s{RAlt up}{LCtrl up}
    return

; Tooltip removal helper
RemoveToolTip:
    SetTimer, RemoveToolTip, Off
    ToolTip
    return

; ==============================================================================
; HOTKEY TO TOGGLE STATUS DISPLAY
; ==============================================================================
; Press Numpad Dot (.) to show/hide status display
NumpadDot::
    global ShowStatusGUI
    ShowStatusGUI := !ShowStatusGUI
    if (ShowStatusGUI)
        Gui, Status:Show, NoActivate
    else
        Gui, Status:Hide
    return

; Press Numpad Enter to toggle auto-docking feature
NumpadEnter::
    global AutoDockOnNoFireZone
    AutoDockOnNoFireZone := !AutoDockOnNoFireZone
    
    if (AutoDockOnNoFireZone)
        ToolTip, AUTO-DOCK: ENABLED`n(Will auto-request docking near stations)
    else
        ToolTip, AUTO-DOCK: DISABLED
    
    SetTimer, RemoveToolTip, 2000
    return

; ==============================================================================
; INITIALIZATION
; ==============================================================================
; Start status monitoring when script loads
InitStatusMonitoring()

; ==============================================================================
; END OF SCRIPT
; ==============================================================================
