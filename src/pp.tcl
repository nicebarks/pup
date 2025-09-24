proc escape {str} {
    string map [list \
        "\\" {\\} \
        "\"" {\"} \
        "\a" {\a} \
        "\b" {\b} \
        "\f" {\f} \
        "\n" {\n} \
        "\r" {\r} \
        "\t" {\t} \
        "\v" {\v}] $str
}

proc pp {obj {newline {}}} {
    set value [lindex $obj 0]
    switch [lindex $obj 1] {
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
