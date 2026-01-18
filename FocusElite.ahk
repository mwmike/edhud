#Requires AutoHotkey v2.0
; ==============================================================================
; Focus Elite Dangerous Window Script
; ==============================================================================
; This script activates and brings the Elite Dangerous game window to focus
; ==============================================================================

#SingleInstance Force

; Activate Elite Dangerous window
; Try multiple possible window titles
titles := [
    "Elite - Dangerous",
    "ahk_exe EliteDangerous64.exe",
    "Elite Dangerous"
]

found := false
for title in titles {
    if WinExist(title) {
        WinActivate(title)
        found := true
        break
    }
}

if !found {
    MsgBox("Elite Dangerous window not found. Make sure the game is running.", "Error", "Icon!")
}

ExitApp
