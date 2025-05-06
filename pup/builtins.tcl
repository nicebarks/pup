# Stack manipulation
builtin "dup"    {a} {a a} {}
builtin "drop"   {a} {} {}
builtin "swap"   {a b} {b a} {}
builtin "unbury" {a b c} {b c a} {}
builtin "bury"   {a b c} {c a b} {}

# Operations with numbers
foreach op {+ - * / || && == !=} {
    builtin $op {lhs rhs} {result} "set result \[expr \$lhs $op \$rhs]"
}

# Variables and user-defined words
builtin "defun" {quot name} {} {
    global userWords
    dict set userWords $name kind word
    dict set userWords $name value $quot
}
builtin "define" {value name} {} {
    global userWords
    dict set userWords $name kind variable
    dict set userWords $name value $value
}

# Operations with quotations
builtin "call" {quot} {} {
    upvar stack stack
    interpretInner stack $quot
}

builtin "quote" {obj} {quot} {
    set quot [quote $obj]
}

builtin "curry" {obj quot} {curried} {
    set qobj [quote $obj]
    set curried [linsert $quot 0 $qobj]
}

# control flow
builtin "if" {true false value} {} {
    upvar stack stack
    if $value {
        interpretInner stack $true
    } else {
        interpretInner stack $false
    }
}

builtin "times" {code times} {} {
    upvar stack stack
    for {set i 0} {$i < $times} {incr i} {
        interpretInner stack $code
    }
}

builtin "times-index" {code times} {} {
    upvar stack stack
    for {set i 0} {$i < $times} {incr i} {
        stkPush stack $i
        interpretInner stack $code
    }
}

# etc.
builtin "nl" {}  {} { puts "" }
builtin "."  {a} {} { puts -nonewline $a }
builtin ".s" {}  {} {
    upvar stack stack
    puts [lreverse $stack]
}
