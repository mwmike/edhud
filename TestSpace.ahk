#Requires AutoHotkey v2.0
; Test script to debug space key issue

; Test 1: Event mode
TestEventMode() {
    SendMode("Event")
    SetKeyDelay(50, 50)
    
    if WinExist("ahk_exe EliteDangerous64.exe") {
        WinActivate "ahk_exe EliteDangerous64.exe"
        Sleep 100
        Send "{Space down}"
        Sleep 100
        Send "{Space up}"
        MsgBox("Event mode test complete")
    } else {
        MsgBox("Elite not running")
    }
}

; Test 2: Input mode
TestInputMode() {
    SendMode("Input")
    SetKeyDelay(50, 50)
    
    if WinExist("ahk_exe EliteDangerous64.exe") {
        WinActivate "ahk_exe EliteDangerous64.exe"
        Sleep 100
        Send "{Space down}"
        Sleep 100
        Send "{Space up}"
        MsgBox("Input mode test complete")
    } else {
        MsgBox("Elite not running")
    }
}

; Test 3: Play mode
TestPlayMode() {
    SendMode("Play")
    
    if WinExist("ahk_exe EliteDangerous64.exe") {
        WinActivate "ahk_exe EliteDangerous64.exe"
        Sleep 100
        SendPlay "{Space down}"
        Sleep 100
        SendPlay "{Space up}"
        MsgBox("Play mode test complete")
    } else {
        MsgBox("Elite not running")
    }
}

; Test 4: Direct space send (like main script)
TestDirectSend() {
    SendMode("Input")
    
    if WinExist("ahk_exe EliteDangerous64.exe") {
        WinActivate "ahk_exe EliteDangerous64.exe"
        Sleep 100
        Send "{Space}"
        MsgBox("Direct send test complete")
    } else {
        MsgBox("Elite not running")
    }
}

; Run all tests
MsgBox("Test 1: Event Mode - Press OK when Elite is in focus")
TestEventMode()
Sleep 1000

MsgBox("Test 2: Input Mode - Press OK when Elite is in focus")
TestInputMode()
Sleep 1000

MsgBox("Test 3: Play Mode - Press OK when Elite is in focus")
TestPlayMode()
Sleep 1000

MsgBox("Test 4: Direct Send - Press OK when Elite is in focus")
TestDirectSend()

MsgBox("All tests complete! Which one worked?")
ExitApp
