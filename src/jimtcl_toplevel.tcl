package require history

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
    puts "the pup is here! :o3"
    puts "(press Control-D to say goodbye to it.)\n"

    while {1} {
        set prompt "\[[llength $stack]\]> "
        set line {}

        if {[history getline $prompt line] < 0} {exit 0}
        if {[string length $line] > 0} {history add $line}
        
        try {
            interpret stack [lex $line]
        } on {error} {result} {
            puts "! $result"
        }
    }
}
