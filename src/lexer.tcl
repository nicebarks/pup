package require oo

class Lexer {
    tokens {}
    nesting 0
    partial {}
    complete {}
    comments 0
}

Lexer method scancomments {} {set comments 1}
Lexer method skipcomments {} {set comments 0}

Lexer method finish {} {
    set tk $tokens
    set tokens {}
    set nesting 0
    set partial {}
    set complete {}
    return $tk
}

Lexer method scan {str} {
    set cursor 0
    set len [expr {[string length $str] - 1}]

    if {$complete ne {}} {
        set scanner {}
        switch $complete {
            "\[" {set scanner scanquotation}
            "\"" {set scanner scanstring}
            "\(" {set scanner scancomment}
        }
        set token [$self $scanner]
        if {$token ne {}} {
            lappend tokens $token
        }
        if {$complete ne {}} {
            return $complete
        }
    }
    
    if {$cursor > $len} {
        return $complete
    }
    
    while {$cursor <= $len} {
        if {[string is space [string index $str $cursor]]} {
            set matches [regexp -inline -indices -start $cursor {[ \t\r\n+]} $str]
            if {[set matchCount [llength $matches]] != 0} {
                set end [lindex $matches [expr {$matchCount - 1}] 1]
                if {$end == $len} {
                    break
                } else {
                    set cursor [expr {$end + 1}]
                }
            }
        }
        set char [string index $str $cursor]
        
        set scanner scanword
        switch -- $char {
            "\(" {
                incr cursor
                set nesting 1
                set scanner scancomment
            }
            "\"" {
                incr cursor
                set partial {}
                set scanner scanstring
            }
            "\[" {
                incr cursor
                set partial {}
                set nesting 1
                set scanner scanquotation
            }
        }

        set token [$self $scanner]
        if {$token ne {}} {
            lappend tokens $token
        }
    }

    return $complete
}

# Scanners
Lexer method scanword {} {
    upvar 2 str str len len cursor cursor
    
    set nextws [expr {$len + 1}]
    set matches [regexp -inline -indices -start $cursor {[ \"\t\r\n\[\]]+} $str]
    if {[llength $matches] != 0} {
        set nextws [lindex $matches 0 0]
    }
    set token [string range $str $cursor [expr {$nextws - 1}]]
    set kind word
    if {[string is double $token]} {
        set kind number
    }
    set cursor [expr {$nextws + 1}]

    if {$token eq {}} {
        return {}
    }
    list $token $kind
}

Lexer method scanquotation {} {
    upvar 2 str str len len cursor cursor
    set start $cursor
    while {1} {
        set char [string index $str $cursor]
        if {$cursor > $len} {
            set complete "\["
            append partial [string range $str $start [expr {$cursor - 1}]]
            return {}
        }
        if {$char eq "\["} {
            incr nesting
        } elseif {$char eq "\]"} {
            incr nesting -1
            if {$nesting == 0} {
                set complete {}
                break
            }
        }
        incr cursor
    }

    set token [string range $str $start [expr {[incr cursor] - 2}]]
    if {$partial ne {}} {set token [join [list $partial $token] " "]}
    
    set l [[$self classname]]
    $l scan "$token"
    list [$l finish] quotation
}

Lexer method scanstring {} {
    upvar 2 str str cursor cursor len len

    set final {}
    while {1} {
        set char [string index $str $cursor]

        if {$cursor > $len} {
            set complete "\""
            append partial [join $final ""]
            return ""
        }

        switch -- $char {
            "\\" {
                switch -- [string index $str [incr cursor]] {
                    "\\" { lappend final "\\" }
                    "\"" { lappend final "\"" }
                    "a"  { lappend final "\a" }
                    "b"  { lappend final "\b" }
                    "f"  { lappend final "\f" }
                    "n"  { lappend final "\n" }
                    "r"  { lappend final "\r" }
                    "t"  { lappend final "\t" }
                    "v"  { lappend final "\v" }
                    default {
                        error "unknown escape sequence '\\[string index $str $cursor]'"
                    }
                }
            }
            "\"" {
                set complete {}
                break
            }
            default {
                lappend final $char
            }
        }
        incr cursor
    }

    incr cursor
    if {$partial ne {}} {
        append partial [join $final ""]
        list $partial "string"
    } else {
        list [join $final ""] "string"
    }
}

Lexer method scancomment {} {
    upvar 2 str str len len cursor cursor
    set start $cursor
    while {1} {
        set char [string index $str $cursor]
        if {$cursor > $len} {
            set complete "\("
            if {$comments} {
                append partial [string range $str $start [expr {$cursor - 1}]]
            }
            return {}
        }
        if {$char eq "\("} {
            incr nesting
        } elseif {$char eq "\)"} {
            incr nesting -1
            if {$nesting == 0} {
                set complete {}
                break
            }
        }
        incr cursor
    }

    incr cursor

    if {$comments} {
        set token [string range $str $start [expr {[incr cursor] - 2}]]
        if {$partial ne {}} {set token [join [list $partial $token] " "]}
        list $token comment
    } else {
        return {}
    }
}
