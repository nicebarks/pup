## BUILT-IN WORDS
set builtins {}
proc builtin {name inputs outputs code} {
    global builtins
    dict set builtins $name name $name
    dict set builtins $name inputs $inputs
    dict set builtins $name outputs $outputs
    dict set builtins $name code $code
}

## VALUE WRAPPING
proc typeof {obj} {
    lindex $obj 1
}
proc valueof {obj} {
    lindex $obj 0
}
proc istype {obj type} {
    set objtype [typeof $obj]
    switch $type {
        boolean { expr 1 }
        default { expr {$objtype eq $type} }
    }
}
proc truthy {obj} {
    if {[typeof $obj] eq "f"} {
        return 0
    } else {
        return 1
    }
}

source pp.tcl

## USER DICTIONARY
set dictionary {}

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
proc dispatch {__varName __csName __word} {
    # Everything is prefixed with two underscores to avoid name clashing with
    # the built-in's arguments, since they run in the same scope and everything.

    upvar $__varName __stack
    upvar $__csName __callstack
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
            set __actual [typeof [set $__varname]]
            if {![istype [set $__varname] $__expected]} {
                error "$__word: expected $__expected for argument `$__varname', got $__actual"
            }
            if {$__expected eq "boolean"} {
                set $__varname [truthy [set $__varname]]
            } else {
                set $__varname [lindex [set $__varname] 0]
            }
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

proc interpret {stackVar callstackVar tokens {frame {}}} {
    upvar $stackVar stack $callstackVar callstack
    global builtins dictionary

    if {$frame ne {}} {
        push callstack [list $frame 0]
    }

    for {set i 0} {$i < [llength $tokens]} {incr i} {
        set token [lindex $tokens $i]
        set lexeme [lindex $token 0]
        set kind  [lindex $token 1]

        lset callstack 0 1 $i
        switch $kind {
            word {
                if {[dict exists $builtins $lexeme]} {
                    push callstack [list "<builtin $lexeme>" 0]
                    try {
                        dispatch stack callstack $lexeme
                    } finally {
                        pop callstack frame
                    }
                } elseif {[dict exists $dictionary $lexeme]} {
                    set value [dict get $dictionary $lexeme value]
                    if {[dict get $dictionary $lexeme callable]} {
                        push callstack [list $lexeme 0]
                        try {
                            interpret stack callstack $value
                        } on {error} {e} {
                            pop callstack frame
                            error $e
                        }
                    } else {
                        push stack $value
                    }
                } else {
                    puts "? $lexeme"
                }
            }
            comment {continue}
            default {push stack $token}
        }
    }

    if {$frame ne {}} {
        pop callstack frame
    }
}

source builtins.tcl
