#!/usr/bin/env tclsh

# Let's try this again!

## VALUE WRAPPING
proc typeof {obj} {
    lindex $obj 1
}
proc valueof {obj} {
    lindex $obj 0
}
proc pp {obj {newline {}}} {
    set value [valueof $obj]
    switch [typeof $obj] {
        word {
            puts {*}$newline $value
        }
        string {
            puts -nonewline "\""
            puts -nonewline $value
            puts {*}$newline "\""
        }
        number {
            puts {*}$newline $value
        }
        quotation {
            puts -nonewline "\["
            foreach obj $value {
                puts -nonewline " "
                pp $obj -nonewline
            }
            puts {*}$newline " \]"
        }
    }
}

## USER DICTIONARY
set dictionary {}

## BUILT-IN WORDS
set builtins {}
proc builtin {name inputs outputs code} {
    global builtins
    dict set builtins $name name $name
    dict set builtins $name inputs $inputs
    dict set builtins $name outputs $outputs
    dict set builtins $name code $code
}
source builtins.tcl

## STACK
proc push {listvar elem} {
    upvar 1 $listvar list
    set list [concat [list $elem] $list]
}

proc pop {listvar elemvar} {
    upvar 1 $listvar list $elemvar elem
    set list [lassign $list elem]
}

## INTERPRETER
source lexer.tcl

proc dispatch {__varName __word} {
    # Everything is prefixed with two underscores to avoid name clashing with
    # the built-in's arguments, since they run in the same scope and everything.

    upvar $__varName __stack
    upvar #1 builtins __builtins

    set __builtin [dict get $__builtins $__word]
    set __inputs  [dict get $__builtin inputs]
    set __outputs [dict get $__builtin outputs]
    set __code    [dict get $__builtin code]

    if {[llength $__stack] < [llength $__inputs]} {
        error "stack overflow"
    }

    # Handle input values
    foreach __input [lreverse $__inputs] {
        if {[llength $__input] == 2} {
            set __varname [lindex $__input 0]
            pop __stack $__varname
            set __expected [lindex $__input 1]
            set __actual [typeof [set [lindex $__input 0]]]
            if {$__actual ne $__expected} {
                error "$__word: expected $__expected for argument `[lindex $__input 0]', got $__actual"
            }
            set $__varname [lindex [set $__varname] 0]
        } else {
            pop __stack $__input
        }
    }

    # Handle output values
    set __upvalues {}
    foreach __output $__outputs {
        if {[lsearch $__inputs $__output] == -1} {
            lappend __upvalues $__output $__output
        }
    }
    if {[llength $__upvalues]} {
        set __upvalues [linsert $__upvalues 0 "upvar"]
    }

    eval $__upvalues ";" $__code

    foreach __output $__outputs {
        push __stack [set $__output]
    }
}

proc interpret {stackVar tokens} {
    upvar $stackVar stack
    global builtins dictionary

    foreach token $tokens {
        set lexeme [lindex $token 0]
        set kind   [lindex $token 1]
        set quoted [lindex $token 2]

        if {$quoted eq "quoted"} {
            push stack [lrange $token 0 1]
        } else {
            switch $kind {
                word {
                    if {[dict exists $builtins $lexeme]} {
                        dispatch stack $lexeme
                    } elseif {[dict exists $dictionary $lexeme]} {
                        set value [dict get $dictionary $lexeme value]
                        if {[dict get $dictionary $lexeme callable]} {
                            interpret stack $value
                        } else {
                            push stack $value
                        }
                    } else {
                        puts "? $lexeme"
                    }
                }
                default {
                    push stack $token
                }
            }
        }
    }
}

## REPL:
package require tclreadline
puts "the pup is here! :o3"
puts "(press Control-D to say goodbye to it.)\n"

tclreadline::readline eofchar {exit}

set stack {}
while 1 {
    set prompt "\[[llength $stack]\]> "
    set code [tclreadline::readline read $prompt]
    interpret stack [lex $code]
}
