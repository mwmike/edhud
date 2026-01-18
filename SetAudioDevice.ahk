#Requires AutoHotkey v2.0
; ==============================================================================
; Audio Device Switcher
; ==============================================================================
; Usage: SetAudioDevice.ahk [ProfileName]
; If no profile specified, uses first enabled profile from config
; ==============================================================================

#SingleInstance Force
#Include JSON.ahk

; Load configuration
Config := Map()
configFile := A_ScriptDir "\EliteDangerousConfig.json"

try {
    configText := FileRead(configFile)
    Config := JSON_Parse(configText)
} catch as err {
    MsgBox("Failed to load EliteDangerousConfig.json!`n`nError: " err.Message, "Config Error", "Icon!")
    ExitApp
}

; Check if audio_devices section exists
if (!Config.Has("audio_devices")) {
    MsgBox("No 'audio_devices' section found in config file!", "Config Error", "Icon!")
    ExitApp
}

audioConfig := Config["audio_devices"]

; Determine which profile to use
profileName := ""
if (A_Args.Length >= 1) {
    profileName := A_Args[1]
} else {
    ; Use first enabled profile
    if (audioConfig.Has("profiles")) {
        for profile in audioConfig["profiles"] {
            if (profile.Has("enabled") && profile["enabled"]) {
                profileName := profile["name"]
                break
            }
        }
    }
}

if (profileName = "") {
    MsgBox("No audio profile specified and no enabled profile found in config!", "Audio Config Error", "Icon!")
    ExitApp
}

; Find the specified profile
selectedProfile := ""
if (audioConfig.Has("profiles")) {
    for profile in audioConfig["profiles"] {
        if (profile.Has("name") && profile["name"] = profileName) {
            selectedProfile := profile
            break
        }
    }
}

if (selectedProfile = "") {
    MsgBox("Audio profile '" profileName "' not found in config!", "Audio Config Error", "Icon!")
    ExitApp
}

; Find nircmd.exe
nircmdPath := FindNirCmd()
if (nircmdPath = "") {
    MsgBox("nircmd.exe not found!`n`nPlease download NirCmd from:`nhttps://www.nirsoft.net/utils/nircmd.html`n`nPlace nircmd.exe in the script directory.", "NirCmd Required", "Icon!")
    ExitApp
}

devicesChanged := []

; Set playback device if specified
if (selectedProfile.Has("playback") && audioConfig.Has("playback")) {
    playbackKey := selectedProfile["playback"]
    if (audioConfig["playback"].Has(playbackKey)) {
        deviceName := audioConfig["playback"][playbackKey]
        try {
            RunWait(nircmdPath ' setdefaultsounddevice "' deviceName '" 1', , "Hide")
            devicesChanged.Push("Playback: " deviceName)
        } catch {
            MsgBox("Failed to set playback device: " deviceName, "Audio Error", "Icon!")
        }
    }
}

; Set recording device if specified
if (selectedProfile.Has("recording") && audioConfig.Has("recording")) {
    recordingKey := selectedProfile["recording"]
    if (audioConfig["recording"].Has(recordingKey)) {
        deviceName := audioConfig["recording"][recordingKey]
        try {
            RunWait(nircmdPath ' setdefaultsounddevice "' deviceName '" 2', , "Hide")
            devicesChanged.Push("Recording: " deviceName)
        } catch {
            MsgBox("Failed to set recording device: " deviceName, "Audio Error", "Icon!")
        }
    }
}

; Show visual feedback
if (devicesChanged.Length > 0) {
    message := "AUDIO PROFILE: " profileName "`n`n"
    for device in devicesChanged {
        message .= device "`n"
    }
    ShowToolTip(message, 2000)
    Sleep(2100)
}

ExitApp

; ==============================================================================
; Visual Feedback Function
; ==============================================================================
ShowToolTip(text, duration) {
    ; Create GUI tooltip in center of screen
    myGui := Gui("+AlwaysOnTop -Caption +ToolWindow")
    myGui.BackColor := "0x1E1E1E"
    myGui.SetFont("s14 c0xFFFFFF Bold", "Segoe UI")
    
    myText := myGui.Add("Text", "Center w500", text)
    myText.Opt("+Background0x1E1E1E")
    
    myGui.Show("AutoSize Center NoActivate")
    
    ; Auto-close after duration
    SetTimer(() => myGui.Destroy(), -duration)
}

FindNirCmd() {
    if FileExist(A_ScriptDir "\nircmd.exe")
        return A_ScriptDir "\nircmd.exe"
    
    try {
        RunWait('cmd.exe /c where nircmd.exe > "' A_Temp '\nircmd_path.txt"', , "Hide")
        if FileExist(A_Temp "\nircmd_path.txt") {
            content := FileRead(A_Temp "\nircmd_path.txt")
            FileDelete(A_Temp "\nircmd_path.txt")
            if (content != "") {
                path := StrSplit(content, "`n")[1]
                path := Trim(path, " `r`n`t")
                if FileExist(path)
                    return path
            }
        }
    }
    
    return ""
}
