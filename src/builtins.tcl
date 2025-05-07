## BUILT-IN WORDS
set builtins {}
proc builtin {name inputs outputs code} {
    global builtins
    dict set builtins $name name $name
    dict set builtins $name inputs $inputs
    dict set builtins $name outputs $outputs
    dict set builtins $name code $code
}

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
foreach op {+ - / * % && || == !=} {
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

builtin "curry" {obj {quot quotation}} {curry} {
    set curry [list [linsert $quot 0 $obj] "quotation"]
}

builtin "compose" {{quot1 quotation} {quot2 quotation}} {compose} {
    set compose [list [list {*}$quot1 {*}$quot2] "quotation"]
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
    interpret __stack $quot
}
builtin "2keep" {x y {quot quotation}} {x y} {
    push __stack $x
    push __stack $y
    interpret __stack $quot
}

builtin "3keep" {x y z {quot quotation}} {x y z} {
    push __stack $x
    push __stack $y
    push __stack $z
    interpret __stack $quot
}

builtin "bi" {x {p quotation} {q quotation}} {} {
    push __stack $x
    interpret __stack $p
    push __stack $x
    interpret __stack $q
}
builtin "2bi" {x y {p quotation} {q quotation}} {} {
    push __stack $x
    push __stack $y
    interpret __stack $p
    push __stack $x
    push __stack $y
    interpret __stack $q    
}
builtin "3bi" {x y z {p quotation} {q quotation}} {} {
    push __stack $x
    push __stack $y
    push __stack $z
    interpret __stack $p
    push __stack $x
    push __stack $y
    push __stack $z
    interpret __stack $q    
}

builtin "tri" {x {p quotation} {q quotation} {r quotation}} {} {
    push __stack $x
    interpret __stack $p
    push __stack $x
    interpret __stack $q
    push __stack $x
    interpret __stack $r
}
builtin "2tri" {x y {p quotation} {q quotation} {r quotation}} {} {
    push __stack $x
    push __stack $y
    interpret __stack $p
    push __stack $x
    push __stack $y
    interpret __stack $q
    push __stack $x
    push __stack $y
    interpret __stack $r
}
builtin "3tri" {x y z {p quotation} {q quotation} {r quotation}} {} {
    push __stack $x
    push __stack $y
    push __stack $z
    interpret __stack $p
    push __stack $x
    push __stack $y
    push __stack $z
    interpret __stack $q
    push __stack $x
    push __stack $y
    push __stack $z
    interpret __stack $r
}

builtin "bi*" {x y {p quotation} {q quotation}} {} {
    push __stack $x
    interpret __stack $p
    push __stack $y
    interpret __stack $q
}
builtin "2bi*" {w x y z {p quotation} {q quotation}} {} {
    push __stack $w
    push __stack $x
    interpret __stack $p
    push __stack $y
    push __stack $z
    interpret __stack $q
}

builtin "tri*" {x y z {p quotation} {q quotation} {r quotation}} {} {
    push __stack $x
    interpret __stack $p
    push __stack $y
    interpret __stack $q
    push __stack $z
    interpret __stack $r
}
builtin "2tri*" {u v w x y z {p quotation} {q quotation} {r quotation}} {} {
    push __stack $u
    push __stack $v
    interpret __stack $p
    push __stack $w
    push __stack $x
    interpret __stack $q
    push __stack $y
    push __stack $z
    interpret __stack $r
}

builtin "bi@" {x y {quot quotation}} {} {
    push __stack $x
    interpret __stack $quot
    push __stack $y
    interpret __stack $quot
}
builtin "2bi@" {w x y z {quot quotation}} {} {
    push __stack $w
    push __stack $x
    interpret __stack $quot
    push __stack $y
    push __stack $z
    interpret __stack $quot
}

builtin "tri@" {x y z {quot quotation}} {} {
    push __stack $x
    interpret __stack $quot
    push __stack $y
    interpret __stack $quot
    push __stack $z
    interpret __stack $quot
}
builtin "2tri@" {u v w x y z {quot quotation}} {} {
    push __stack $u
    push __stack $v
    push __stack $w
    interpret __stack $quot
    push __stack $x
    push __stack $y
    push __stack $z
    interpret __stack $quot
}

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
builtin ".words" {} {} {
    global builtins
    global dictionary
    dict for {k _} $builtins {
        puts -nonewline "$k "
    }
    dict for {k _} $dictionary {
        puts -nonewline "$k "
    }
    puts ""
}
