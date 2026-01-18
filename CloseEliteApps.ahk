#Requires AutoHotkey v2.0
; ==============================================================================
; Close Elite Dangerous Applications Script
; ==============================================================================
; This script closes applications defined in EliteDangerousConfig.json
; Supports scripts and processes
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

; Check if elite_apps section exists
if (!Config.Has("elite_apps")) {
    MsgBox("No 'elite_apps' section found in config file!", "Config Error", "Icon!")
    ExitApp
}

appsClosed := 0
appsFailed := []

; Process each app in configuration (in reverse order for cleanup)
loop Config["elite_apps"].Length {
    index := Config["elite_apps"].Length - A_Index + 1
    app := Config["elite_apps"][index]
    
    ; Skip if disabled
    if (app.Has("enabled") && !app["enabled"])
        continue
    
    appName := app.Has("name") ? app["name"] : "Unknown App"
    appType := app.Has("type") ? app["type"] : "process"
    
    success := false
    
    ; Handle script type (AHK scripts)
    if (appType = "script" && app.Has("path")) {
        scriptName := app["path"]
        if (CloseScript(scriptName)) {
            success := true
        }
    }
    ; Handle process type (executables)
    else if (appType = "process" && app.Has("process_name")) {
        if (CloseProcess(app["process_name"])) {
            success := true
        }
    }
    
    if (success)
        appsClosed++
    else
        appsFailed.Push(appName " (not running)")
}

; Show completion message
message := "Elite Dangerous Applications:`n`n"
message .= "Closed: " appsClosed

if (appsFailed.Length > 0) {
    message .= "`nNot Running: " appsFailed.Length "`n`n"
    for failedApp in appsFailed {
        message .= "  - " failedApp "`n"
    }
}

MsgBox(message, "Close Elite Apps", "T2")
ExitApp

; ==============================================================================
; FUNCTIONS
; ==============================================================================

CloseScript(scriptName) {
    DetectHiddenWindows(true)
    SetTitleMatchMode(2)
    
    try {
        ; Try to close AHK script by window title
        if WinExist(scriptName " ahk_class AutoHotkey") {
            WinClose()
            Sleep(500)
            return true
        }
    }
    return false
}

CloseProcess(processName) {
    try {
        ; Check if process exists
        if ProcessExist(processName) {
            ProcessClose(processName)
            Sleep(500)
            return true
        }
    }
    return false
}
