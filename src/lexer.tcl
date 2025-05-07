proc scanreference {} {
    upvar code code cursor cursor len len
    incr cursor 1
    set token [scanword]
    list [lindex $token 0] "word" "quoted"
}

proc scanquote {} {
    upvar code code cursor cursor len len
    incr cursor 1
    set token [scanword]
    list [lindex $token 0] "string"
}

proc scanstring {} {
    upvar code code cursor cursor len len
    set final {}
    incr cursor 1; # skip quote
    while 1 {
        if {$cursor > $len} {
            error "unterminated string literal"
        }
        set chr [string index $code $cursor]
        switch $chr {
            "\\" {
                incr cursor 1
                switch [string index $code $cursor] {
                    "\"" { lappend final "\"" }
                    "\\" { lappend final "\\" }
                    "n"  { lappend final "\n" }
                }
            }
            "\""    {break}
            default {lappend final $chr}
        }
        incr cursor 1
    }
    incr cursor 1
    list [join $final ""] "string"
}

proc scanword {} {
    upvar code code cursor cursor len len
    set nextws [expr {$len + 1}]
    set matches [regexp -inline -indices -start $cursor {[ \"\t\r\n\[\]]+} $code]
    if {[llength $matches] > 0} {
        set nextws [lindex $matches 0 0]
    }
    set token [string range $code $cursor [expr {$nextws - 1}]]
    set kind "word"
    if [string is double $token] {
        set kind "number"
    }
    set cursor [expr {$nextws + 1}]
    list $token $kind
}

proc scanquotation {} {
    upvar code code cursor cursor len len
    set start [expr {$cursor + 1}]
    set nesting 0

    while 1 {
        set chr [string index $code $cursor]; # 
        if {$cursor > $len} {
            error "unterminated quotation"
        } elseif {$chr eq "\["} {
            incr nesting 1
        } elseif {$chr eq "\]"} {
            incr nesting -1
            if {$nesting == 0} {
                break
            }
        }

        incr cursor 1
    }

    set token [string range $code $start [expr {$cursor - 1}]]
    incr cursor 1
    list [lex $token] "quotation"
}

proc scancomment {} {
    upvar code code cursor cursor len len
    set start [expr {$cursor + 1}]
    set nesting 0

    while 1 {
        set chr [string index $code $cursor]
        if {$cursor > $len} {
            error "unterminated comment"
        } elseif {$chr eq "("} {
            incr nesting 1
        } elseif {$chr eq ")"} {
            incr nesting -1
            if {$nesting == 0} {
                break
            }
        }
        incr cursor 1
    }
    incr cursor 1
    return ""
}

proc lex {code} {
    set tokens {}
    set quoted {}
    set cursor 0
    set len [expr {[string length $code] - 1}]

    while {$cursor <= $len} {
        if [string is space [string index $code $cursor]] {
            set matches [regexp -inline -indices -start $cursor {[ \t\r\n]+} $code]
            if [set matchCount [llength $matches]] {
                set end [lindex $matches [expr {$matchCount - 1}] 1]
                if {$end == $len} {
                    break
                } else {
                    set cursor [expr {$end + 1}]
                }
            }
        }
        set scanner scanword
        switch [string index $code $cursor] {
            "("  {set scanner scancomment}
            "\"" {set scanner scanstring}
            "\[" {set scanner scanquotation}
            "\\" {set scanner scanreference}
            "\'" {set scanner scanquote}
        }
        set token [$scanner]
        if {$token ne ""} {
            lappend tokens $token
        }
    }

    return $tokens
}
