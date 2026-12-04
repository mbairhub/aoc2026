#!/usr/bin/env tclsh

set file [lindex $argv 0]
if {$file eq ""} {
    set file [file join [file dirname [info script]] input.txt]
}
set fh [open $file r]
set data [read $fh]
close $fh

set s [string map {\n "" \r "" " " "" \t ""} $data]
set n [string length $s]

set zipped {}
set i 0
foreach c [split $s {}] {
    if {$c ne "?"} { lappend zipped $i $c }
    incr i
}

for {set k 1} {$k <= $n} {incr k} {
    set seen [dict create]
    set ok 1
    foreach {p c} $zipped {
        set r [expr {$p % $k}]
        if {[dict exists $seen $r]} {
            if {[dict get $seen $r] ne $c} { set ok 0; break }
        } else {
            dict set seen $r $c
        }
    }
    if {$ok} { puts $k; exit 0 }
}
