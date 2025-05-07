#!/usr/bin/env tclsh

package require tclreadline
source interp.tcl

puts "the pup is here! :o3"
puts "(press Control-D to say goodbye to it.)\n"

tclreadline::readline eofchar {exit}

set stack {}
while 1 {
    set prompt "\[[llength $stack]\]> "
    set code [tclreadline::readline read $prompt]
    interpret stack [lex $code]
}
