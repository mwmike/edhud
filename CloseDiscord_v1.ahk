; ==============================================================================
; Close Discord Application Script (AutoHotkey v1)
; ==============================================================================
; This script closes all Discord processes
; ==============================================================================

#SingleInstance Force

; Close all Discord processes
CloseProcess("Discord.exe")

; Show completion message
MsgBox, 64, Close Discord, Discord has been closed successfully!, 2
ExitApp

; ==============================================================================
; FUNCTIONS
; ==============================================================================

CloseProcess(processName) {
    Process, Exist, %processName%
    if (ErrorLevel != 0) {
        ; Process exists, close it
        Process, Close, %processName%
        Sleep, 500
        
        ; Check if any instances still exist and force close them
        Loop {
            Process, Exist, %processName%
            if (ErrorLevel = 0)
                break
            Process, Close, %processName%
            Sleep, 200
        }
        return true
    }
    return false
}
