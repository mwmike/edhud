#Requires AutoHotkey v2.0
; ==============================================================================
; Test Audio Device Switching with Visual Feedback
; ==============================================================================
; Press Ctrl+Alt+1 through Ctrl+Alt+4 to switch between different audio devices
; Press Ctrl+Alt+0 to show current device
; Press Ctrl+Alt+Q to exit
; ==============================================================================

#SingleInstance Force

; Set tray icon tooltip to show script is running
A_IconTip := "Audio Switcher Active`nCtrl+Alt+1-4: Switch`nCtrl+Alt+0: Show Current"

; Show startup message
ShowToolTip("AUDIO SWITCHER ACTIVE`n`n1: CORSAIR | 2: Speakers`n3: Rift | 4: Realtek`nCtrl+Alt+0: Show Current", 3000)

; Ctrl+Alt+1 - Switch to Headset Earphone (CORSAIR)
^!1:: {
    SwitchAudio("Headset Earphone", "Headset Earphone (CORSAIR)")
}

; Ctrl+Alt+2 - Switch to Speakers
^!2:: {
    SwitchAudio("Speakers", "Speakers")
}

; Ctrl+Alt+3 - Switch to Oculus Rift Headset
^!3:: {
    SwitchAudio("Headphones", "Oculus Rift Headset")
}

; Ctrl+Alt+4 - Switch to Realtek Digital Output
^!4:: {
    SwitchAudio("Realtek Digital Output", "Realtek Digital Output")
}

; Ctrl+Alt+0 - Show current audio device
^!0:: {
    ShowCurrentDevice()
}

; Ctrl+Alt+Q to exit
^!q::ExitApp

; ==============================================================================
; Functions
; ==============================================================================

SwitchAudio(deviceName, displayName) {
    Run A_ScriptDir "\SetAudioDevice.ahk `"" deviceName "`""
    Sleep(200)  ; Brief delay for switch to complete
    
    ; Show confirmation with friendly display name
    ShowToolTip("AUDIO DEVICE`n`n" displayName, 2000)
}

ShowCurrentDevice() {
    ; Simple approach - just remind user to check Windows settings
    ShowToolTip("Check your volume icon`nto see current device", 2000)
}

ShowToolTip(text, duration) {
    ; Create GUI tooltip in center of screen
    myGui := Gui("+AlwaysOnTop -Caption +ToolWindow")
    myGui.BackColor := "0x1E1E1E"
    myGui.SetFont("s14 c0xFFFFFF Bold", "Segoe UI")
    
    myText := myGui.Add("Text", "Center w400", text)
    myText.Opt("+Background0x1E1E1E")
    
    myGui.Show("AutoSize Center NoActivate")
    
    ; Auto-close after duration
    SetTimer(() => myGui.Destroy(), -duration)
}
