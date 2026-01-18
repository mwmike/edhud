#Requires AutoHotkey v2.0
; ==============================================================================
; Open Elite Dangerous Applications Script
; ==============================================================================
; This script opens applications defined in EliteDangerousConfig.json
; Supports scripts, executables, and Microsoft Store apps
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

appsOpened := 0
appsFailed := []

; Process each app in configuration
for app in Config["elite_apps"] {
    ; Skip if disabled
    if (app.Has("enabled") && !app["enabled"])
        continue
    
    appName := app.Has("name") ? app["name"] : "Unknown App"
    appType := app.Has("type") ? app["type"] : "process"
    
    success := false
    
    ; Handle script type (AHK scripts)
    if (appType = "script") {
        if (app.Has("path")) {
            scriptPath := A_ScriptDir "\" app["path"]
            if FileExist(scriptPath) {
                try {
                    Run(scriptPath)
                    Sleep(1000)
                    success := true
                } catch {
                    appsFailed.Push(appName " (script error)")
                }
            } else {
                appsFailed.Push(appName " (file not found)")
            }
        }
    }
    ; Handle process type (executables)
    else if (appType = "process") {
        ; Try Microsoft Store app first if store_id provided
        if (app.Has("store_id")) {
            try {
                Run("shell:AppsFolder\" app["store_id"])
                Sleep(1000)
                success := true
            }
        }
        
        ; If store app didn't work, try file paths
        if (!success && app.Has("paths")) {
            for path in app["paths"] {
                ; Expand environment variables
                expandedPath := path
                expandedPath := StrReplace(expandedPath, "%LOCALAPPDATA%", EnvGet("LOCALAPPDATA"))
                expandedPath := StrReplace(expandedPath, "%APPDATA%", EnvGet("APPDATA"))
                expandedPath := StrReplace(expandedPath, "%PROGRAMFILES%", EnvGet("ProgramFiles"))
                
                if FileExist(expandedPath) {
                    try {
                        Run(expandedPath)
                        Sleep(1000)
                        success := true
                        break
                    } catch {
                        ; Try next path
                    }
                }
            }
        }
        
        if (!success) {
            appsFailed.Push(appName " (not found)")
        }
    }
    
    if (success)
        appsOpened++
}

; Show completion message
message := "Elite Dangerous Applications:`n`n"
message .= "Opened: " appsOpened

if (appsFailed.Length > 0) {
    message .= "`nFailed: " appsFailed.Length "`n`n"
    for failedApp in appsFailed {
        message .= "  - " failedApp "`n"
    }
}

MsgBox(message, "Open Elite Apps", appsFailed.Length > 0 ? "Icon!" : "T2")
ExitApp
