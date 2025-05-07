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
foreach op {+ - / * == !=} {
    builtin $op {{a number} {b number}} {c} \
        "set c \[list \[expr \$a $op \$b\] {number}\]"
}

## WORD OPERATIONS
builtin "execute" {{word word}} {} {
    dispatch __stack $word
}

builtin ">quotation" {{word word}} {quot} {
    set quot [list [list [list $word "word"]] "quotation"]
}

## QUOTATION OPERATIONS
builtin "call" {{quot quotation}} {} {
    interpret __stack $quot
}

builtin "curry" {obj {quot quotation}} {curried} {
    set curried [list [linsert $quot 0 $obj] "quotation"]
}

## COMBINATORS
builtin "dip" {x {quot quotation}} {x} \
    [dict get $builtins call code]

## CONTROL FLOW
builtin "if" {{true quotation} {false quotation} {bool number}} {} {
    if $bool {
        interpret __stack $true
    } else {
        interpret __stack $false
    }
}
builtin "times" {{quot quotation} {times number}} {} {
    for {set i 0} {$i < $times} {incr i} {
        interpret __stack $quot
    }
}
builtin "indexed-times" {{quot quotation} {times number}} {} {
    for {set i 0} {$i < $times} {incr i} {
        push __stack [list $i "number"]
        interpret __stack $quot
    }
}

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
    puts -nonewline "Stk: < "
    foreach obj [lreverse $__stack] {
        pp $obj -nonewline
        puts -nonewline " "
    }
    puts ">"
}
