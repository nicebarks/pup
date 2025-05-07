source interp.tcl
set stack {}

if {$argc >= 1} {
    set filename [lindex $argv 0]
    set arguments [lrange $argv 1 end]

    set fp [open $filename r]
    fconfigure $fp -buffering line
    
    while { [gets $fp data] >= 0 } {
        interpret stack [lex $data]
    }
    close $fp
} else {
    package require tclreadline
    tclreadline::readline initialize ""
    tclreadline::readline eofchar {exit}
    tclreadline::readline historyexpansion 0
    tclreadline::readline builtincompleter 0
    tclreadline::readline customcompleter pup_complete
    
    puts "the pup is here! :o3"
    puts "(press Control-D to say goodbye to it.)\n"

    while 1 {
        set prompt "\[[llength $stack]\]> "
        set code [tclreadline::readline read $prompt]
        interpret stack [lex $code]
    }
}
