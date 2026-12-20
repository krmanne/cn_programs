set val(stop) 10.0

set ns [new Simulator]

set tracefile [open 5.tr w]
set namfile [open 5.nam w]
$ns trace-all $tracefile
$ns namtrace-all $namfile

set wf0 [open WinFile0 w]
set wf1 [open WinFile1 w]

proc PlotWindow {tcp file} {
    global ns
    set now [$ns now]
    puts $file "$now [$tcp set cwnd_]"
    $ns at [expr $now + 0.1] "PlotWindow $tcp $file"
}

# Nodes
for {set i 0} {$i < 6} {incr i} {
    set n($i) [$ns node]
}

$n(0) label "Source0"
$n(1) label "Source1"
$n(2) label "R1"
$n(3) label "R2"
$n(4) label "Dest0"
$n(5) label "Dest1"

# Colors
$ns color 1 red
$ns color 2 green
$ns color 3 blue
$ns color 4 orange

# LANs and router connection
$ns newLan "$n(0) $n(1) $n(2)" 0.5Mb 40ms LL Queue/DropTail MAC/802_3 Channel
$ns duplex-link $n(2) $n(3) 10Mb 100ms DropTail
$ns duplex-link-op $n(2) $n(3) queuePos 0.5
$ns newLan "$n(3) $n(4) $n(5)" 0.5Mb 40ms LL Queue/DropTail MAC/802_3 Channel

# Error model
set loss [new ErrorModel]
$loss ranvar [new RandomVariable/Uniform]
$loss drop-target [new Agent/Null]
$ns lossmodel $loss $n(2) $n(3)

# TCP connections and FTP applications
foreach i {0 1} {
    set tcp($i) [new Agent/TCP]
    set sink($i) [new Agent/TCPSink]
    set ftp($i) [new Application/FTP]

    $ns attach-agent $n($i) $tcp($i)
    $ns attach-agent $n([expr $i + 4]) $sink($i)
    $ns connect $tcp($i) $sink($i)

    $tcp($i) set packetSize_ 1500
    $tcp($i) set class_ [expr $i + 1]

    $ftp($i) attach-agent $tcp($i)
}

# FTP start and stop times
$ns at 0.1 "$ftp(0) start"
$ns at 9.8 "$ftp(0) stop"
$ns at 1.0 "$ftp(1) start"
$ns at 9.9 "$ftp(1) stop"

# Congestion window plotting
$ns at 0.1 "PlotWindow $tcp(0) $wf0"
$ns at 0.5 "PlotWindow $tcp(1) $wf1"

proc finish {} {
    global ns tracefile namfile

    $ns flush-trace
    close $tracefile
    close $namfile

    exec nam 5.nam &
    exec xgraph WinFile0 WinFile1 &
    exit 0
}

$ns at $val(stop) "finish"
$ns run
