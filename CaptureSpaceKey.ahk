#Requires AutoHotkey v2.0
; ==============================================================================
; Capture Space Key Test
; ==============================================================================
; This script captures what happens when you press the spacebar
; and shows all the details about the key press
; ==============================================================================

#SingleInstance Force

global KeyLog := ""

; Capture any key press
~*Space::
{
    global KeyLog
    
    ; Get key information
    vk := Format("0x{:X}", GetKeyVK("Space"))
    sc := Format("0x{:X}", GetKeySC("Space"))
    state := GetKeyState("Space", "P") ? "Physical: DOWN" : "Physical: UP"
    
    KeyLog .= "Space pressed!`n"
    KeyLog .= "Virtual Key: " vk "`n"
    KeyLog .= "Scan Code: " sc "`n"
    KeyLog .= "State: " state "`n"
    KeyLog .= "Time: " A_TickCount "`n"
    KeyLog .= "------------------------`n"
    
    ToolTip KeyLog
}

~*Space Up::
{
    global KeyLog
    KeyLog .= "Space released!`n"
    KeyLog .= "------------------------`n"
    ToolTip KeyLog
}

; Press F1 to test sending space to Elite (Event mode)
F1::
{
    ToolTip "Sending Space with Event mode..."
    
    if WinExist("ahk_exe EliteDangerous64.exe") {
        WinActivate "ahk_exe EliteDangerous64.exe"
        Sleep 100
        
        oldMode := A_SendMode
        SendMode "Event"
        SetKeyDelay 50, 50
        
        Send "{Space down}"
        Sleep 100
        Send "{Space up}"
        
        SendMode oldMode
        ToolTip "Event mode space sent!"
    } else {
        ToolTip "Elite not running!"
    }
    
    SetTimer () => ToolTip(), -2000
}

; Press F2 to test sending space with scan code
F2::
{
    ToolTip "Sending Space with scan code..."
    
    if WinExist("ahk_exe EliteDangerous64.exe") {
        WinActivate "ahk_exe EliteDangerous64.exe"
        Sleep 100
        
        oldMode := A_SendMode
        SendMode "Event"
        SetKeyDelay 50, 50
        
        ; Send using scan code instead
        Send "{sc039 down}"
        Sleep 100
        Send "{sc039 up}"
        
        SendMode oldMode
        ToolTip "Scan code space sent!"
    } else {
        ToolTip "Elite not running!"
    }
    
    SetTimer () => ToolTip(), -2000
}

; Press F3 to test Input mode
F3::
{
    ToolTip "Sending Space with Input mode..."
    
    if WinExist("ahk_exe EliteDangerous64.exe") {
        WinActivate "ahk_exe EliteDangerous64.exe"
        Sleep 100
        
        oldMode := A_SendMode
        SendMode "Input"
        
        Send "{Space}"
        
        SendMode oldMode
        ToolTip "Input mode space sent!"
    } else {
        ToolTip "Elite not running!"
    }
    
    SetTimer () => ToolTip(), -2000
}

; Press F4 to clear log
F4::
{
    global KeyLog := ""
    ToolTip ""
}

; Press ESC to exit
Esc::ExitApp

ToolTip "Capture Space Test Running`n`nPress SPACE to capture`nF1 = Send Event mode`nF2 = Send with scan code`nF3 = Send Input mode`nF4 = Clear log`nESC = Exit"
