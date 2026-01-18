#Requires AutoHotkey v2.0
; ==============================================================================
; Send Key Script (Elite Dangerous Compatible)
; ==============================================================================
; Sends keyboard commands including single keys and modifier combinations
; Optimized for Elite Dangerous game input
; Usage: SendKey.ahk <key1> <key2> <key3> ...
;        SendKey.ahk <count> <key> ...  (repeat key count times)
;        SendKey.ahk hold=<ms> <key>    (hold key for specified milliseconds)
;        SendKey.ahk #<number>          (send literal number key, not repeat count)
; 
; Examples: 
;   SendKey.ahk down_arrow enter
;   SendKey.ahk 4 down_arrow enter
;   SendKey.ahk lalt+t
;   SendKey.ahk lctrl+w
;   SendKey.ahk lalt+lctrl+e
;   SendKey.ahk lctrl+1 lctrl+2
;   SendKey.ahk hold=6000 lctrl+numpad_1
;   SendKey.ahk #0 #1 #2          (press literal keys 0, 1, 2)
; 
; Valid single keys: enter, backspace, right_arrow, left_arrow, up_arrow, down_arrow, esc
; Valid modifiers: lalt, ralt, lctrl, rctrl, lshift, rshift
; Valid letter keys: a-z, 0-9, and special keys like tab, space, minus, equals, etc.
; Note: Prefix numbers with # to send as literal keys (e.g., #0 sends key "0")
; ==============================================================================

#SingleInstance Force

; Set more reliable input method for games
SendMode("Event")
SetKeyDelay(50, 50)  ; Delay between keys and press duration

; Elite Dangerous window detection and activation
ActivateElite() {
    ; Try to activate Elite Dangerous window
    if WinExist("ahk_exe EliteDangerous64.exe")
    {
        WinActivate "ahk_exe EliteDangerous64.exe"
        Sleep 100  ; Wait for window to become active
        return true
    }
    return false
}

; Global delay between keys (can be overridden)
global KeyDelay := 500  ; Default 500ms between keys
global NextKeyDelay := 500  ; Delay to use for next key

; Check if parameter was provided
if (A_Args.Length = 0) {
    MsgBox("No parameter provided.`n`nUsage: SendKey.ahk [delay=ms] <key1> [delay=ms] <key2> ...`n`nExamples:`n  SendKey.ahk 3 w s a delay=1000 space`n  SendKey.ahk delay=200 w s delay=750 space`n  SendKey.ahk lalt+t", "Error", "Icon!")
    ExitApp
}

; Check for initial delay parameter
startIndex := 1
if (A_Args.Length >= 1 && InStr(A_Args[1], "delay=")) {
    delayStr := StrReplace(A_Args[1], "delay=", "")
    if IsInteger(delayStr) {
        global KeyDelay := Integer(delayStr)
        global NextKeyDelay := Integer(delayStr)
    }
    startIndex := 2  ; Skip the delay parameter
}

; Map simple parameter names to AHK key names
simpleKeyMap := Map(
    "enter", "Enter",
    "backspace", "Backspace",
    "right_arrow", "Right",
    "left_arrow", "Left",
    "up_arrow", "Up",
    "down_arrow", "Down",
    "esc", "Escape",
    "tab", "Tab",
    "space", "sc039",
    "minus", "-",
    "equals", "=",
    "page_up", "PgUp",
    "page_down", "PgDn",
    "home", "Home",
    "end", "End",
    "insert", "Ins",
    "delete", "Del",
    "lalt", "LAlt",
    "ralt", "RAlt",
    "lctrl", "LControl",
    "rctrl", "RControl",
    "lshift", "LShift",
    "rshift", "RShift"
)

; Add all letters and numbers to the map
Loop 26 {
    letter := Chr(96 + A_Index)  ; a-z
    simpleKeyMap[letter] := letter
}
Loop 10 {
    num := String(A_Index - 1)  ; 0-9
    simpleKeyMap[num] := num
}

; Add common special keys
specialKeys := ["f", "r", "q", "e", "w", "s", "t", "g", "h", "y", "j", "z", "numpad_1", "numpad_2", "numpad_3", "numpad_4", "numpad_5", "numpad_6", "numpad_7", "numpad_8", "numpad_9", "numpad_0"]
for key in specialKeys {
    if !simpleKeyMap.Has(key) {
        if (InStr(key, "numpad_")) {
            simpleKeyMap[key] := "Numpad" SubStr(key, 8)
        }
    }
}

; Function to send a key combination
SendKeyCombination(keyString, holdDuration := 0) {
    global simpleKeyMap

    NormalizeKeyPart(part) {
        return StrLower(Trim(part))
    }

    ResolveKeyName(keyParam) {
        global simpleKeyMap
        keyParam := NormalizeKeyPart(keyParam)
        return simpleKeyMap.Has(keyParam) ? simpleKeyMap[keyParam] : keyParam
    }

    KeyDown(keyName) {
        Send("{" keyName " down}")
    }

    KeyUp(keyName) {
        Send("{" keyName " up}")
    }
    
    ; Check if it contains modifiers (+ sign)
    if (InStr(keyString, "+")) {
        parts := StrSplit(keyString, "+")
        modifiers := []
        mainKey := ""
        
        ; Parse modifiers and main key
        for part in parts {
            part := NormalizeKeyPart(part)
            if (part = "lalt" || part = "ralt" || part = "lctrl" || part = "rctrl" || part = "lshift" || part = "rshift") {
                modifiers.Push(part)
            } else {
                mainKey := part
            }
        }

        if (mainKey = "") {
            MsgBox("Invalid key combo (missing main key): " keyString, "Error", "Icon!")
            ExitApp
        }

        ; Press modifiers first, then main key. A small gap improves chord detection in games.
        pressed := []
        try {
            for mod in modifiers {
                modName := ResolveKeyName(mod)
                KeyDown(modName)
                pressed.Push(modName)
                Sleep(30)
            }

            mainName := ResolveKeyName(mainKey)
            KeyDown(mainName)
            pressed.Push(mainName)

            ; Hold the keys down if holdDuration is specified
            Sleep(holdDuration > 0 ? holdDuration : 80)
        } finally {
            ; Release keys in reverse order (main key first).
            Loop pressed.Length {
                keyName := pressed[pressed.Length - A_Index + 1]
                KeyUp(keyName)
                Sleep(10)
            }
        }

        Sleep(80)
    } else {
        ; Single key without modifiers
        keyParam := StrLower(keyString)
        
        if !simpleKeyMap.Has(keyParam) {
            MsgBox("Invalid key: " keyParam, "Error", "Icon!")
            ExitApp
        }
        
        ; If holding, send key down, hold, then key up (guaranteed release)
        if (holdDuration > 0) {
            keyName := simpleKeyMap[keyParam]
            try {
                KeyDown(keyName)
                Sleep(holdDuration)
            } finally {
                KeyUp(keyName)
            }
        } else {
            ; Send as single press (not down/up) - more reliable for space key
            Send("{" simpleKeyMap[keyParam] "}")
        }
        Sleep(80)
    }
}

; Process each parameter
index := startIndex
isFirstAction := true

; Activate Elite Dangerous before sending any keys
if (!ActivateElite()) {
    MsgBox("Elite Dangerous is not running!`n`nMake sure EliteDangerous64.exe is running.", "Error", "Icon!")
    ExitApp
}

while (index <= A_Args.Length) {
    param := A_Args[index]
    
    ; Check if this is a delay parameter
    if (InStr(param, "delay=")) {
        delayStr := StrReplace(param, "delay=", "")
        if IsInteger(delayStr) {
            global NextKeyDelay := Integer(delayStr)
        }
        index++
        continue  ; Skip to next parameter
    }
    
    ; Check if this is a hold parameter
    holdDuration := 0
    if (InStr(param, "hold=")) {
        holdStr := StrReplace(param, "hold=", "")
        if IsInteger(holdStr) {
            holdDuration := Integer(holdStr)
        }
        index++
        
        ; Make sure there's a key following the hold parameter
        if (index > A_Args.Length) {
            MsgBox("Missing key after hold parameter", "Error", "Icon!")
            ExitApp
        }
        
        param := A_Args[index]  ; Get the key to hold
    }
    
    ; Check if parameter starts with # (literal key, not repeat count)
    isLiteralKey := false
    if (SubStr(param, 1, 1) = "#") {
        isLiteralKey := true
        param := SubStr(param, 2)  ; Strip the # prefix
    }
    
    ; Check if parameter is a number (for repeat count) - but not if it's a literal key
    if (!isLiteralKey && IsInteger(param)) {
        repeatCount := Integer(param)
        index++
        
        ; Make sure there's a key following the number
        if (index > A_Args.Length) {
            MsgBox("Missing key after repeat count: " repeatCount, "Error", "Icon!")
            ExitApp
        }
        
        keyParam := A_Args[index]
        
        ; Send the key multiple times
        Loop repeatCount {
            if (!isFirstAction) {
                Sleep(NextKeyDelay)
                global NextKeyDelay := KeyDelay  ; Reset to default after use
            }
            SendKeyCombination(keyParam, holdDuration)
            isFirstAction := false
        }
    } else {
        ; Single key or combination
        if (!isFirstAction) {
            Sleep(NextKeyDelay)
            global NextKeyDelay := KeyDelay  ; Reset to default after use
        }
        SendKeyCombination(param, holdDuration)
        isFirstAction := false
    }
    
    index++
}

ExitApp
