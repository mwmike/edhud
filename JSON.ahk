; ==============================================================================
; JSON Parser for Elite Dangerous Status.json
; ==============================================================================
; Lightweight JSON parser for reading Status.json
; Based on simplified parsing - only needs to handle ED's status format
; AutoHotkey v2 compatible

JSON_Parse(json) {
    ; Remove whitespace
    json := RegExReplace(json, "[\r\n\t]", "")
    
    ; Create object
    obj := Map()
    
    ; Extract timestamp
    if RegExMatch(json, '"timestamp":"([^"]+)"', &match)
        obj["timestamp"] := match[1]
    
    ; Extract event
    if RegExMatch(json, '"event":"([^"]+)"', &match)
        obj["event"] := match[1]
    
    ; Extract Flags (primary status bitfield)
    if RegExMatch(json, '"Flags":(\d+)', &match)
        obj["Flags"] := Integer(match[1])
    
    ; Extract Flags2 (secondary status bitfield)
    if RegExMatch(json, '"Flags2":(\d+)', &match)
        obj["Flags2"] := Integer(match[1])
    
    ; Extract Pips [sys, eng, wep]
    if RegExMatch(json, '"Pips":\[(\d+),(\d+),(\d+)\]', &match) {
        obj["Pips"] := Array()
        obj["Pips"].Push(Integer(match[1]))
        obj["Pips"].Push(Integer(match[2]))
        obj["Pips"].Push(Integer(match[3]))
    }
    
    ; Extract FireGroup
    if RegExMatch(json, '"FireGroup":(\d+)', &match)
        obj["FireGroup"] := Integer(match[1])
    
    ; Extract GuiFocus
    if RegExMatch(json, '"GuiFocus":(\d+)', &match)
        obj["GuiFocus"] := Integer(match[1])
    
    ; Extract Fuel
    if RegExMatch(json, '"Fuel":\{"FuelMain":([0-9.]+),"FuelReservoir":([0-9.]+)\}', &match) {
        obj["Fuel"] := Map()
        obj["Fuel"]["FuelMain"] := Float(match[1])
        obj["Fuel"]["FuelReservoir"] := Float(match[2])
    }
    
    ; Extract Cargo
    if RegExMatch(json, '"Cargo":(\d+)', &match)
        obj["Cargo"] := Integer(match[1])
    
    ; Extract LegalState
    if RegExMatch(json, '"LegalState":"([^"]+)"', &match)
        obj["LegalState"] := match[1]
    
    ; Extract BodyName
    if RegExMatch(json, '"BodyName":"([^"]+)"', &match)
        obj["BodyName"] := match[1]
    
    ; Extract Latitude/Longitude
    if RegExMatch(json, '"Latitude":([0-9.\-]+)', &match)
        obj["Latitude"] := Float(match[1])
    if RegExMatch(json, '"Longitude":([0-9.\-]+)', &match)
        obj["Longitude"] := Float(match[1])
    
    ; Extract Heading
    if RegExMatch(json, '"Heading":([0-9.\-]+)', &match)
        obj["Heading"] := Float(match[1])
    
    ; Extract Altitude
    if RegExMatch(json, '"Altitude":([0-9.\-]+)', &match)
        obj["Altitude"] := Float(match[1])
    
    ; Extract Destination
    if RegExMatch(json, '"Destination":\{[^\}]+\}', &match) {
        destJson := match[0]
        obj["Destination"] := Map()
        
        if RegExMatch(destJson, '"System":([0-9]+)', &sysMatch)
            obj["Destination"]["System"] := sysMatch[1]
        if RegExMatch(destJson, '"Body":([0-9]+)', &bodyMatch)
            obj["Destination"]["Body"] := bodyMatch[1]
        if RegExMatch(destJson, '"Name":"([^"]+)"', &nameMatch)
            obj["Destination"]["Name"] := nameMatch[1]
    }
    
    ; Extract Balance (credits)
    if RegExMatch(json, '"Balance":([0-9]+)', &match)
        obj["Balance"] := Integer(match[1])
    
    ; Parse config file structure (nested objects)
    ; Extract status_gui section
    if RegExMatch(json, '"status_gui":\s*\{([^\}]+)\}', &match) {
        guiJson := match[1]
        obj["status_gui"] := Map()
        
        if RegExMatch(guiJson, '"enabled":\s*(true|false)', &m)
            obj["status_gui"]["enabled"] := (m[1] = "true") ? true : false
        if RegExMatch(guiJson, '"x_position":\s*(-?\d+)', &m)
            obj["status_gui"]["x_position"] := Integer(m[1])
        if RegExMatch(guiJson, '"y_position":\s*(-?\d+)', &m)
            obj["status_gui"]["y_position"] := Integer(m[1])
        if RegExMatch(guiJson, '"width":\s*(\d+)', &m)
            obj["status_gui"]["width"] := Integer(m[1])
        if RegExMatch(guiJson, '"height":\s*(\d+)', &m)
            obj["status_gui"]["height"] := Integer(m[1])
        if RegExMatch(guiJson, '"transparency":\s*(\d+)', &m)
            obj["status_gui"]["transparency"] := Integer(m[1])
        if RegExMatch(guiJson, '"check_interval":\s*(\d+)', &m)
            obj["status_gui"]["check_interval"] := Integer(m[1])
    }
    
    ; Extract auto_docking section
    if RegExMatch(json, '"auto_docking":\s*\{([^\]]+\])', &match) {
        dockJson := match[1]
        obj["auto_docking"] := Map()
        
        if RegExMatch(dockJson, '"enabled":\s*(true|false)', &m)
            obj["auto_docking"]["enabled"] := (m[1] = "true") ? true : false
        
        ; Extract sequence array
        if RegExMatch(dockJson, '"sequence":\s*\[([^\]]+)\]', &seqMatch) {
            obj["auto_docking"]["sequence"] := []
            seqStr := seqMatch[1]
            ; Split by comma and clean up quotes
            Loop Parse, seqStr, ","
            {
                item := Trim(A_LoopField)
                item := RegExReplace(item, '^"', "")
                item := RegExReplace(item, '"$', "")
                obj["auto_docking"]["sequence"].Push(item)
            }
        }
    }
    
    ; Extract auto_honk section
    if RegExMatch(json, '"auto_honk":\s*\{([^\}]+)\}', &match) {
        honkJson := match[1]
        obj["auto_honk"] := Map()
        
        if RegExMatch(honkJson, '"enabled":\s*(true|false)', &m)
            obj["auto_honk"]["enabled"] := (m[1] = "true") ? true : false
        if RegExMatch(honkJson, '"fire_group":\s*(\d+)', &m)
            obj["auto_honk"]["fire_group"] := Integer(m[1])
        if RegExMatch(honkJson, '"fire_key":\s*"([^"]+)"', &m)
            obj["auto_honk"]["fire_key"] := m[1]
        if RegExMatch(honkJson, '"hold_duration":\s*(\d+)', &m)
            obj["auto_honk"]["hold_duration"] := Integer(m[1])
        if RegExMatch(honkJson, '"delay_after_jump":\s*(\d+)', &m)
            obj["auto_honk"]["delay_after_jump"] := Integer(m[1])
    }
    
    ; Extract keybindings section (simplified - gets all key:value pairs)
    if RegExMatch(json, '"keybindings":\s*\{([^\}]+)\}', &match) {
        bindJson := match[1]
        obj["keybindings"] := Map()
        
        ; Match all "key":"value" pairs
        pos := 1
        while RegExMatch(bindJson, '"([^"]+)":\s*"([^"]+)"', &m, pos) {
            obj["keybindings"][m[1]] := m[2]
            pos := m.Pos + m.Len
        }
    }
    
    return obj
}

; Parse bit flags from Status.json
CheckFlag(flags, bit) {
    return (flags & (1 << bit)) ? 1 : 0
}
