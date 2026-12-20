# Simulation parameters
set val(chan) Channel/WirelessChannel
set val(prop) Propagation/TwoRayGround
set val(netif) Phy/WirelessPhy
set val(mac) Mac/802_11
set val(ifq) Queue/DropTail/PriQueue
set val(ll) LL
set val(ant) Antenna/OmniAntenna
set val(ifqlen) 50
set val(nn) 8
set val(rp) AODV
set val(x) 1000
set val(y) 1000
set val(stop) 10.0

# Simulator and trace files
set ns [new Simulator]
set tracefile [open out.tr w]
set namfile [open out.nam w]
$ns trace-all $tracefile
$ns namtrace-all-wireless $namfile $val(x) $val(y)

# Topology
set topo [new Topography]
$topo load_flatgrid $val(x) $val(y)
create-god $val(nn)

# Wireless configuration
$ns node-config \
    -adhocRouting $val(rp) \
    -llType $val(ll) \
    -macType $val(mac) \
    -ifqType $val(ifq) \
    -ifqLen $val(ifqlen) \
    -antType $val(ant) \
    -propType $val(prop) \
    -phyType $val(netif) \
    -channelType $val(chan) \
    -topoInstance $topo \
    -agentTrace ON \
    -routerTrace ON \
    -macTrace ON \
    -movementTrace OFF

# Create nodes
for {set i 0} {$i < $val(nn)} {incr i} {
    set n($i) [$ns node]
}

# Position nodes and assign labels
foreach {i x y label} {
    0 250 500 AP1
    1 150 500 STA1
    2 150 600 STA2
    3 650 500 AP2
    4 750 500 STA3
    5 750 600 STA4
    6 450 500 DS
    7 250 650 STA5
} {
    $n($i) set X_ $x
    $n($i) set Y_ $y
    $n($i) set Z_ 0
    $n($i) label $label
    $ns initial_node_pos $n($i) 20
}

# TCP connections and FTP applications
foreach src {1 4} dst {5 2} fid {1 2} {
    set tcp($fid) [new Agent/TCP]
    set sink($fid) [new Agent/TCPSink]
    set ftp($fid) [new Application/FTP]

    $tcp($fid) set packetSize_ 1000
    $tcp($fid) set fid_ $fid

    $ns attach-agent $n($src) $tcp($fid)
    $ns attach-agent $n($dst) $sink($fid)
    $ns connect $tcp($fid) $sink($fid)

    $ftp($fid) attach-agent $tcp($fid)

    $ns at 1.0 "$ftp($fid) start"
    $ns at 9.0 "$ftp($fid) stop"
}

# Finish
proc finish {} {
    global ns tracefile namfile

    $ns flush-trace
    close $tracefile
    close $namfile

    puts "\n================================"
    puts "ESS Simulation Completed"
    puts "================================"
    puts "Trace file: out.tr"
    puts "NAM file: out.nam"

    exit 0
}

$ns at $val(stop) "finish"
$ns run
