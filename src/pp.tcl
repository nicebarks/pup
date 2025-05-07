proc escape {str} {
    string map [list "\n" {\n} "\\" {\\} "\"" {\"}] $str
}

proc pp {obj {newline {}}} {
    set value [valueof $obj]
    switch [typeof $obj] {
        t {
            puts {*}$newline "t"
        }
        f {
            puts {*}$newline "f"
        }
        word {
            puts {*}$newline $value
        }
        string {
            puts -nonewline "\""
            puts -nonewline [escape $value]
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
