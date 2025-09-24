#!/usr/bin/env jimsh

try {
    set jimsh [env JIMSH]
} on {error} {} {
    set jimsh [exec which jimsh]
}

if {$argc != 2} {
    puts stderr "usage: $argv0 outfile infile"
    exit 1
}

proc process {outfp path} {
    puts $outfp "### $path"
    set fp [open $path r]
    while {[gets $fp buf] >= 0} {
        if {[regexp {^\s*source\s+(.*)$} $buf line include]} {
            process $outfp "src/$include"
        } else {
            puts $outfp $buf
        }
    }
    puts $outfp ""
    close $fp
}

set outfile [lindex $argv 0]
set outfp [open $outfile w]

set infile [lindex $argv 1]

puts $outfp "#!$jimsh\n"
process $outfp $infile
close $outfp
