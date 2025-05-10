#!/usr/bin/env jimsh

set jimsh ""
if {[dict exists $env JIMSH]} {
    set jimsh [dict get $env JIMSH]
} else {
    set jimsh [exec {*}"which jimsh"]
}

if {$argc < 2} {
    puts stderr "usage: $argv0 outfile infiles..."
    exit 1
}

proc process {outfp path} {
    $outfp puts "### $path"
    set fp [open $path r]
    while {[$fp gets buf] >= 0} {
        if {[regexp {^\s*source\s+(.*)$} $buf line include]} {
            puts "  :: $path -> $include"
            process $outfp "src/$include"
        } else {
            $outfp puts $buf
        }
    }
    $outfp puts ""
    $fp close
}

set outfile [lindex $argv 0]
set infiles [lrange $argv 1 end]

set outfp [open $outfile w]
$outfp puts "#!$jimsh\n"

foreach infile $infiles {
    process $outfp $infile
}
$outfp close
