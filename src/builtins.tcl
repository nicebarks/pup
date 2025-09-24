## STACK MANIPULATION
builtin "dup" {a} {a a} {}
builtin "drop" {a} {} {}
builtin "swap" {a b} {b a} {}
builtin "bury" {a b c} {c a b} {}
builtin "unbury" {a b c} {b c a} {}
builtin "over" {a b} {a b a} {}

builtin "2dup" {a b} {a b a b} {}
builtin "2drop" {a b} {} {}
builtin "2swap" {a b c d} {c d a b} {}
builtin "2bury" {a b c d e f} {e f a b c d} {}
builtin "2unbury" {a b c d e f} {c d e f a b} {}

builtin "3dup" {a b c} {a b c a b c} {}
builtin "3drop" {a b c} {} {}
builtin "3swap" {a b c d e f} {d e f a b c} {}
builtin "3bury" {a b c d e f g h i} {g h i a b c d e f} {}
builtin "3unbury" {a b c d e f g h i} {d e f g h i a b c} {}

builtin "clearstack" {} {} {set __stack {}} 

builtin ">quotation" {{n number}} {q} {
    set q [list [lreverse [lrange $__stack 0 $n]] "quotation"]
    set __stack [lreplace $__stack 0 $n]
}

builtin "t" {} {t} {set t {{} t}}
builtin "f" {} {f} {set f {{} f}}

## USER DICTIONARY
builtin "define" {{obj quotation} {name string}} {} {
    global dictionary
    dict set dictionary $name name $name
    dict set dictionary $name value $obj
    dict set dictionary $name callable 1
}

builtin "set" {obj {name string}} {} {
    global dictionary
    dict set dictionary $name name $name
    dict set dictionary $name value $obj
    dict set dictionary $name callable 0
}

## NUMBER OPERATIONS
foreach op {+ - / * % >> << & | ^} name {+ - / * mod >> << bitand bitor bitxor} {
    builtin $name {{a number} {b number}} {c} \
        "set c \[list \[ expr { \$a $op \$b } \] {number}\]"
}

builtin "bitnot" {{a number}} {b} {
    set b [list [expr {~$a}] {number}]
}

## BOOLEAN OPERATIONS
foreach op {&& ||} name {and or} {
    builtin $name {{a boolean} {b boolean}} {c} \
        "if {\$a $op \$b} {set c {{} t}} else {set c {{} f}}"
}

builtin "not" {{a boolean}} {b} {
    if {$a} {
        set b {{} f}
    } else {
        set b {{} t}
    }
}

foreach op {== != < > <= >=} strop {eq ne lt gt le ge} tm {ne eq ne ne ne ne} {
    builtin $op {a b} {c} \
        "if {\[typeof \$a\] $tm \[typeof \$b\]} {
             set c {{} f}
         } else {
             set vala \[valueof \$a\]
             set valb \[valueof \$b\]
             switch \[typeof \$a\] {
                 number  {set c \[expr {\$vala $op \$valb}\]}
                 default {set c \[expr {\$vala $strop \$valb}\]}
             }
             if {\$c} {
                 set c {{} t}
             } else {
                 set c {{} f}
             }
         }"
}

builtin "==" {a b} {c} {
    if {[typeof $a] ne [typeof $b]} {
        set c {{} f}
    } else {
        set vala [valueof $a]
        set valb [valueof $b]
        switch [typeof $a] {
            number  {set c [expr {$vala == $valb}]}
            default {set c [expr {$vala eq $valb}]}
        }
        if {$c} {
            set c {{} t}
        } else {
            set c {{} f}
        }
    }
}

builtin "!=" {a b} {c} {
    if {[typeof $a] ne [typeof $b]} {
        set c {{} t}
    } else {
        set vala [valueof $a]
        set valb [valueof $b]
        switch [typeof $a] {
            number  {set c [expr {$vala != $valb}]}
            default {set c [expr {$vala ne $valb}]}
        }
        if {$c} {
            set c {{} t}
        } else {
            set c {{} f}
        }
    }
}

## WORD OPERATIONS
builtin "execute" {{word word}} {} {
    dispatch __stack __callstack $word "(execute)"
}
builtin ">word" {{s string}} {w} {
    set w [list $s word]
}

## QUOTATION OPERATIONS
builtin "call" {{quot quotation}} {} {
    interpret __stack __callstack $quot "(call)"
}

builtin "1quotation" {a} {quot} {
    set quot [list [list $a] "quotation"]
}

builtin "curry" {obj {quot quotation}} {curry} {
    set curry [list [linsert $quot 0 $obj] "quotation"]
}

builtin "compose" {{quot1 quotation} {quot2 quotation}} {compose} {
    set compose [list [list {*}$quot1 {*}$quot2] "quotation"]
}

## QUOTATIONS AS LISTS
builtin "nth" {{i number} {v quotation}} {o} {
    if {$i > [llength $v]} {
        error "sequence index out of bounds"
    }
    set o [lindex $v $i]
}
builtin "?nth" {{i number} {v quotation}} {o} {
    if {$i > [llength $v]} {
        set o {{} f}
    } else {
        set o [lindex $v $i]
    }
}

## COMBINATORS
builtin "dip" {x {quot quotation}} {x} \
    [dict get $builtins call code]
builtin "2dip" {x y {quot quotation}} {x y} \
    [dict get $builtins call code]
builtin "3dip" {x y z {quot quotation}} {x y z} \
    [dict get $builtins call code]
builtin "4dip" {w x y z {quot quotation}} {w x y z} \
    [dict get $builtins call code]

builtin "keep" {x {quot quotation}} {x} {
    push __stack $x
    interpret __stack __callstack $quot "(keep)"
}
builtin "2keep" {x y {quot quotation}} {x y} {
    push __stack $x
    push __stack $y
    interpret __stack __callstack $quot "(2keep)"
}

builtin "3keep" {x y z {quot quotation}} {x y z} {
    push __stack $x
    push __stack $y
    push __stack $z
    interpret __stack __callstack $quot "(3keep)"
}

builtin "bi" {x {p quotation} {q quotation}} {} {
    push __stack $x
    interpret __stack $p "(bi)"
    push __stack $x
    interpret __stack $q "(bi)"
}
builtin "2bi" {x y {p quotation} {q quotation}} {} {
    push __stack $x
    push __stack $y
    interpret __stack $p "(2bi)"
    push __stack $x
    push __stack $y
    interpret __stack $q "(2bi)"
}
builtin "3bi" {x y z {p quotation} {q quotation}} {} {
    push __stack $x
    push __stack $y
    push __stack $z
    interpret __stack $p "(3bi)"
    push __stack $x
    push __stack $y
    push __stack $z
    interpret __stack $q "(3bi)"
}

builtin "tri" {x {p quotation} {q quotation} {r quotation}} {} {
    push __stack $x
    interpret __stack $p "(tri)"
    push __stack $x
    interpret __stack $q "(tri)"
    push __stack $x
    interpret __stack $r "(tri)"
}
builtin "2tri" {x y {p quotation} {q quotation} {r quotation}} {} {
    push __stack $x
    push __stack $y
    interpret __stack $p "(2tri)"
    push __stack $x
    push __stack $y
    interpret __stack $q "(2tri)"
    push __stack $x
    push __stack $y
    interpret __stack $r "(2tri)"
}
builtin "3tri" {x y z {p quotation} {q quotation} {r quotation}} {} {
    push __stack $x
    push __stack $y
    push __stack $z
    interpret __stack $p "(3tri)"
    push __stack $x
    push __stack $y
    push __stack $z
    interpret __stack $q "(3tri)"
    push __stack $x
    push __stack $y
    push __stack $z
    interpret __stack $r "(3tri)"
}

builtin "bi*" {x y {p quotation} {q quotation}} {} {
    push __stack $x
    interpret __stack $p "(bi*)"
    push __stack $y
    interpret __stack $q "(bi*)"
}
builtin "2bi*" {w x y z {p quotation} {q quotation}} {} {
    push __stack $w
    push __stack $x
    interpret __stack $p "(2bi*)"
    push __stack $y
    push __stack $z
    interpret __stack $q "(2bi*)"
}

builtin "tri*" {x y z {p quotation} {q quotation} {r quotation}} {} {
    push __stack $x
    interpret __stack $p "(tri*)"
    push __stack $y
    interpret __stack $q "(tri*)"
    push __stack $z
    interpret __stack $r "(tri*)"
}
builtin "2tri*" {u v w x y z {p quotation} {q quotation} {r quotation}} {} {
    push __stack $u
    push __stack $v
    interpret __stack $p "(2tri*)"
    push __stack $w
    push __stack $x
    interpret __stack $q "(2tri*)"
    push __stack $y
    push __stack $z
    interpret __stack $r "(2tri*)"
}

builtin "bi@" {x y {quot quotation}} {} {
    push __stack $x
    interpret __stack __callstack $quot "(bi@)"
    push __stack $y
    interpret __stack __callstack $quot "(bi@)"
}
builtin "2bi@" {w x y z {quot quotation}} {} {
    push __stack $w
    push __stack $x
    interpret __stack __callstack $quot "(2bi@)"
    push __stack $y
    push __stack $z
    interpret __stack __callstack $quot "(2bi@)"
}

builtin "tri@" {x y z {quot quotation}} {} {
    push __stack $x
    interpret __stack __callstack $quot "(tri@)"
    push __stack $y
    interpret __stack __callstack $quot "(tri@)"
    push __stack $z
    interpret __stack __callstack $quot "(tri@)"
}
builtin "2tri@" {u v w x y z {quot quotation}} {} {
    push __stack $u
    push __stack $v
    push __stack $w
    interpret __stack __callstack $quot "(2tri@)"
    push __stack $x
    push __stack $y
    push __stack $z
    interpret __stack __callstack $quot "(2tri@)"
}

## CONTROL FLOW
builtin "if" {{true quotation} {false quotation} {bool boolean}} {} {
    if $bool {
        interpret __stack __callstack $true "(if true)"
    } else {
        interpret __stack __callstack $false "(if false)"
    }
}
builtin "each" {{lst quotation} {quot quotation}} {} {
    foreach obj $lst {
        push __stack $obj
        interpret __stack __callstack $quot "(each)"
    }
}
builtin "each-index" {{lst quotation} {quot quotation}} {} {
    for {set i 0} {$i < [llength $lst]} {incr i} {
        push __stack [lindex $lst $i]
        push __stack [list $i "number"]
        interpret __stack __callstack $quot "(each-index)"
    }
}
builtin "times" {{quot quotation} {times number}} {} {
    for {set i 0} {$i < $times} {incr i} {
        interpret __stack __callstack $quot "(times)"
    }
}
builtin "each-integer" {{quot quotation} {times number}} {} {
    for {set i 0} {$i < $times} {incr i} {
        push __stack [list $i "number"]
        interpret __stack __callstack $quot "(each-integer)"
    }
}

# TODO: map, filter, etc.

## I/O
builtin "type" {{s string}} {} {
    puts -nonewline $s
}
builtin "nl" {} {} {puts {}}

## PRETTY-PRINTING
builtin "." {obj} {} {
    pp $obj
}
builtin ".s" {} {} {
    puts -nonewline "Stk: "
    foreach obj [lreverse $__stack] {
        pp $obj -nonewline
        puts -nonewline " "
    }
    puts ""
}
builtin ".words" {} {} {
    global builtins
    global dictionary
    puts "builtins: "
    dict for {k _} $builtins {
        puts -nonewline "$k "
    }
    if {$dictionary ne {}} {
        puts "\n"
        puts "user defined words: "
        dict for {k _} $dictionary {
            puts -nonewline "$k "
        }
    }
    puts ""
}

## etc.
builtin "argv" {} {q} {
    global argv
    set args {}
    foreach arg $argv {
        lappend args [list $arg string]
    }
    set q [list $args quotation]
}

builtin "parse" {{s string}} {q} {
    set lx [Lexer]
    $lx scan "$s\n"
    set res [$lx finish]
    if {[llength $res] == 1} {
        set q [lindex $res 0]
    } else {
        set q [list $res quotation]
    }
}
 
builtin "tcl" {{code string}} {} {
    eval $code
}
