#!/usr/bin/env tclsh8

package require sqlite3

proc initdb {} {
    puts -nonewline "initializing database..."
    db eval {
        create table if not exists __pup_word(
            id integer primary key not null,
            name text not null,
            code blob not null
        );
        create table if not exists __pup_data(
            id integer primary key not null,
            data blob not null
        );
        create table if not exists __pup_kv(
            key text primary key,
            value any
        ) without rowid;
    }
    puts " done :o3"
}

# key/value store
proc kvPut {key value} {
    if {[db exists {select * from __pup_kv where key=$key}]} {
        db eval {delete from __pup_kv where key=$key}
    }
    if {[string is integer $value]} {
        db eval {
            insert into __pup_kv (key, value)
            values ($key, cast($value as integer))
        }
    } else {
        db eval {
            insert into __pup_kv (key, value)
            values ($key, cast($value as text))
        }
    }
}
proc kvGet {key} {
    db eval {select value from __pup_kv where key=$key}
}

proc lex {code} {
    set tokens {}
    set nextstr 0
    set cursor 0
    set len [expr [string length $code] - 1]

    while {$cursor < $len} {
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

set builtins {}
proc builtin {name inputs outputs code} {
    global builtins
    dict set builtins $name name $name
    dict set builtins $name inputs $inputs
    dict set builtins $name outputs $outputs
    dict set builtins $name code $code
}

builtin "dup" {a} {b c} {
    set b $a
    set c $a
}
builtin "drop" {a} {} {}

builtin "nl" {} {} { puts "" }
builtin "."  {a} {} { puts -nonewline $a }
foreach op {+ - * /} {
    builtin $op {lhs rhs} {result} "set result \[expr \$lhs $op \$rhs]"
}

builtin "if" {true false value} {} {
    upvar stack stack
    if $value {
        interpretInner stack $true
    } else {
        interpretInner stack $false
    }
}

proc dispatch {varName word} {
    upvar $varName stack
    global builtins

    if [dict exists $builtins $word] {
        set builtin [dict get $builtins $word]

        foreach input [lreverse [dict get $builtin inputs]] {
            stkPop stack $input
        }

        if {[dict get $builtin outputs] ne {}} {
            set upvalues {upvar}
            foreach output [dict get $builtin outputs] {
                lappend upvalues $output $output
            }
            eval $upvalues ";" [dict get $builtin code]
            foreach output [dict get $builtin outputs] {
                stkPush stack [set $output]
            }
        } else {
            eval [dict get $builtin code]
        }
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

# sqlite3 db ":memory:"
# initdb

set stack {}

interpret stack {
    [ "The world still works!" . nl ]
    [ "What the hell?" . nl ]
    1 if
}
