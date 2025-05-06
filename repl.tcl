#!/usr/bin/env tclsh9.0
package require tclreadline
source ./pup.tcl

puts "Welcome to the Pup REPL!"
puts "Press Control-D to exit."
tclreadline::readline eofchar {exit}

set stack {}

while 1 {
    set prompt "\[[llength $stack]]> "
    set code [tclreadline::readline read $prompt]

    if {[string range $code 0 1] ne ";;"} {
        set tokens [lex $code]
        interpretInner stack $tokens

        set final [lindex $tokens end]
        if {[lindex $final 0] eq "." && [lindex $final 1] eq "word"} {
            puts {}
        }
    }
}
