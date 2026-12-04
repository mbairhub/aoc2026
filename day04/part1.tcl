#!/usr/bin/env tclsh

set file [lindex $argv 0]
if {$file eq ""} {
    set file [file join [file dirname [info script]] input.txt]
}

proc min_instructions {line} {
    set n [string length $line]
    for {set k 1} {$k <= $n} {incr k} {
        set seen [dict create]
        set ok 1
        for {set i 0} {$i < $n} {incr i} {
            set c [string index $line $i]
            if {$c eq "?"} { continue }
            set r [expr {$i % $k}]
            if {[dict exists $seen $r]} {
                if {[dict get $seen $r] ne $c} { set ok 0; break }
            } else {
                dict set seen $r $c
            }
        }
        if {$ok} { return $k }
    }
    return $n
}

set fh [open $file r]
set total 0
while {[gets $fh line] >= 0} {
    set line [string trim $line]
    if {$line eq ""} { continue }
    incr total [min_instructions $line]
}
close $fh
puts $total
