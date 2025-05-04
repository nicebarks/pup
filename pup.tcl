#!/usr/bin/env tclsh8

package require sqlite3

proc initdb {} {
    puts -nonewline "initializing database..."
    db eval {
        create table if not exists __pup_word(
            id integer primary key,
            name text not null,
            code blob not null
        );
        create table if not exists __pup_data(
            id integer primary key,
            data blob not null
        );
    }
    puts " done :o3"
}

proc lex {code} {
    set tokens {}
    set nextstr 0
    set cursor 0
    set len [expr [string length $code] - 1]

    while {$cursor < $len} {
        # Skip whitespace
        set matches [regexp -inline -indices -start $cursor {[ \t\r\n]+} $code]
        set match_count [llength $matches]
        
        if {$match_count} {
            set end [lindex $matches [expr $match_count - 1] 1]
            if {$end == $len} { 
                break
            } else {
                set cursor [expr $end + 1]
            }
        }
        
        # Is the current word a string?
        if {[string index $code $cursor] eq "\""} {
            set next_quote [string first "\"" $code [expr $cursor + 1]]
            set token [string range $code [expr $cursor + 1] [expr $next_quote - 1]]
            lappend tokens [list $token string]
            set cursor $next_quote
        } else {
            set next_ws [expr $len + 1]; # Just big and greedy
            set matches [regexp -inline -indices -start $cursor {[ \t\r\n+]} $code]
            if {[llength $matches]} {
                set next_ws [lindex $matches 0 0]
            }
            set token [string range $code $cursor [expr $next_ws - 1]]
            lappend tokens [list $token word]
            set cursor $next_ws
        }
    }

    return $tokens
}

sqlite3 db ":memory:"
puts [lex {: greet "Arf!" type nl ;}]
