# Works with both Tcl 8.6 and Tcl 9.0

proc lex {code} {
    set tokens {}
    set nextstr 0
    set cursor 0
    set len [expr [string length $code] - 1]

    while {$cursor <= $len} {
        # If the cursor is at a whitespace character, advance to the next
        # non-whitespace character.
        if [string is space [string index $code $cursor]] {
            set matches [regexp -inline -indices -start $cursor {[ \t\r\n]+} $code]
            if [set matchCount [llength $matches]] {
                set end [lindex $matches [expr $matchCount - 1] 1]
                if {$end == $len} {
                    break
                } else {
                    set cursor [expr $end + 1]
                }
            }
        }

        # Is the current word a string?
        if {[string index $code $cursor] eq "\""} {
            set nextQuote [string first "\"" $code [expr $cursor + 1]]
            if {$nextQuote == -1} {
                error "unterminated string literal"
            }
            set token [string range $code [expr $cursor + 1] [expr $nextQuote - 1]]
            lappend tokens [list $token literal]
            set cursor [expr 1 + $nextQuote]
        } elseif {[string index $code $cursor] eq "\["} {
            # This one is slightly more complicated as quotations can be nested
            # so it goes character by character.
            set start [expr $cursor + 1]
            set nesting 0
            while 1 {
                if {$cursor > $len} {
                    error "unterminated quotation"
                } elseif {[string index $code $cursor] eq "\["} {
                    incr nesting 1
                } elseif {[string index $code $cursor] eq "]"} {
                    incr nesting -1
                    if {$nesting == 0} {
                        break
                    }
                }
                incr cursor 1
            }
            # Recursive yay!! :D
            lappend tokens [list [lex [string range $code $start [expr $cursor - 1]]] quot]
            incr cursor
        } else {
            set nextWs [expr $len + 1]; # Just big and greedy
            set matches [regexp -inline -indices -start $cursor {[ \t\r\n]+} $code]
            if [llength $matches] {
                set nextWs [lindex $matches 0 0]
            }
            set token [string range $code $cursor [expr $nextWs - 1]]
            set kind word
            if [string is double $token] {
                set kind literal
            }
            lappend tokens [list $token $kind]
            set cursor [expr $nextWs + 1]
        }
    }

    return $tokens
}

proc stkPush {listvar elem} {
    upvar 1 $listvar list
    set list [concat [list $elem] $list]
}

proc stkPop {listvar elemvar} {
    upvar 1 $listvar list $elemvar elem
    set list [lassign $list elem]
}


proc quote {obj} {
    if {[llength $obj] == 1} {
        # Likely a literal, but could also be a singleton
        if {[lindex $obj 0 1] ne ""} {
            # Definitely a quotation... for now
            return [list $obj "quot"]
        } else {
            # It's a literal
            return [list $obj "literal"]
        }
    } else {
        # Definitely a quotation
        return [list $obj "quot"]
    }
}

set builtins  {}
set userWords {}

proc builtin {name inputs outputs code} {
    global builtins
    dict set builtins $name name $name
    dict set builtins $name inputs $inputs
    dict set builtins $name outputs $outputs
    dict set builtins $name code $code
}

source ./pup/builtins.tcl

proc dispatch {varName word} {
    upvar $varName stack
    global builtins userWords

    if [dict exists $builtins $word] {
        set builtin [dict get $builtins $word]
        set inputs [dict get $builtin inputs]

        foreach input [lreverse $inputs] {
            stkPop stack $input
        }

        if {[dict get $builtin outputs] ne {}} {
            set upvalues {}
            foreach output [dict get $builtin outputs] {
                if {[lsearch $inputs $output] == -1} {
                    lappend upvalues $output $output
                }
            }
            if {[llength $upvalues] != 0} {
                set upvalues [linsert $upvalues 0 "upvar"]
            }
            eval $upvalues ";" [dict get $builtin code]
            foreach output [dict get $builtin outputs] {
                stkPush stack [set $output]
            }
        } else {
            eval [dict get $builtin code]
        }
    } elseif [dict exists $userWords $word] {
        set word [dict get $userWords $word]
        if {[dict get $word kind] eq "word"} {
            interpretInner stack [dict get $word value]
        } elseif {[dict get $word kind] eq "variable"} {
            stkPush stack [dict get $word value]
        }
    } else {
        puts "`$word' undefined"
    }
}

proc interpretInner {varName tokens} {
    upvar $varName stack
    foreach token $tokens {
        set lexeme [lindex $token 0]
        set kind [lindex $token 1]

        if {$kind eq "literal" || $kind eq "quot"} {
            stkPush stack $lexeme
        } elseif {$kind eq "word"} {
            dispatch stack $lexeme
        }
    }
}

proc interpret {varName code} {
    upvar $varName stack
    interpretInner stack [lex $code]
}
