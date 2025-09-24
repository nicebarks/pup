package require history

source interp.tcl
source lexer.tcl

set stack {}
set callstack {}
set lexer [Lexer]
$lexer skipcomments

if {$argc >= 1} {
    set filename [lindex $argv 0]
    set fp {}
    if {$filename ne "-"} {
        set fp [open $filename r]
    } else {
        set fp stdin
    }

    while {1} {
        while {1} {
            if {[$fp gets data] < 0} {exit 0}
            if {[string match "#!*" $data]} {continue}
            if {[$lexer scan "$data\n"] eq {}} {break}
        }
        interpret stack callstack [$lexer finish] "<toplevel>"
    }

    $fp close
} else {
    puts "the pup is here! :o3"
    puts "(press Control-D to say goodbye to it.)\n"

    set histfile [env HOME]/.pup_history
    history load $histfile

    while {1} {
        set prompt "[llength $stack]> "
        set cmd {}
        while {1} {
            if {[history getline $prompt line] < 0} {
                exit 0
            }
            set char [$lexer scan "$line\n"]
            
            append cmd [string trim $line]
            if {$char eq "\[" || $char eq "\("} {
                append cmd "\ "
            } elseif {$char eq "\""} {
                append cmd "\\n"
            } elseif {$char eq {}} {
                break
            }

            set prompt "$char> "
        }
        history add $cmd
		history save $histfile
        try {
            interpret stack callstack [$lexer finish] "<toplevel>"
        } on {error} {result} {
            puts "! $result"
        }
    }
}
