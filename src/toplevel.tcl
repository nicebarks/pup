package require history

source interp.tcl
source lexer.tcl

set stack {}
set lexer [Lexer]

if {$argc >= 1} {
    set filename [lindex $argv 0]
    set fp [open $filename r]

    while {1} {
        while {1} {
            if {[$fp gets data] < 0} {exit 0}
            append data "\n"
            set char [$lexer scan $data]
            if {$char eq {}} {
                break
            }
        }
        interpret stack [$lexer finish]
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
            interpret stack [$lexer finish]
        } on {error} {result} {
            puts "! $result"
        }
    }
}
