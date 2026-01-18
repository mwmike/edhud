#Requires AutoHotkey v2.0
; Test hold duration functionality

; Test the SendKey hold function
Run '"' A_AhkPath '" "' A_ScriptDir '\SendKey.ahk" "hold=3000" "lctrl+numpad_1"'

Sleep 5000

MsgBox "Test complete! Did you see the key held for 3 seconds?"
ExitApp
