proc scanreference {} {
    upvar code code cursor cursor len len
    incr cursor 1
    set token [scanword]
    list [lindex $token 0] "word" "quoted"
}

proc scanstring {} {
    upvar code code cursor cursor
    set nextquote [string first "\"" $code [expr $cursor + 1]]
    if {$nextquote == -1} {
        error "unterminated string literal"
    }
    set token [string range $code [expr $cursor + 1] [expr $nextquote - 1]]
    set cursor [expr $nextquote + 1]
    list $token "string"
}

proc scanword {} {
    upvar code code cursor cursor len len
    set nextws [expr $len + 1]
    set matches [regexp -inline -indices -start $cursor {[ \"\t\r\n\[\]]+} $code]
    if {[llength $matches] > 0} {
        set nextws [lindex $matches 0 0]
    }
    set token [string range $code $cursor [expr $nextws - 1]]
    set kind "word"
    if [string is double $token] {
        set kind "number"
    }
    set cursor [expr $nextws + 1]
    list $token $kind
}

proc scanquotation {} {
    upvar code code cursor cursor len len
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

    set token [string range $code $start [expr $cursor - 1]]
    incr cursor 1
    list [lex $token] "quotation"
}

proc lex {code} {
    set tokens {}
    set quoted {}
    set cursor 0
    set len [expr [string length $code] - 1]

    while {$cursor <= $len} {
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
        set scanner scanword
        switch [string index $code $cursor] {
            "\"" {set scanner scanstring}
            "\[" {set scanner scanquotation}
            "\\" {set scanner scanreference}
        }
        lappend tokens [$scanner]
    }

    return $tokens
}
