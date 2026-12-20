# ==================================================
# Experiment: Extended Service Set (ESS) in NS-2
# ==================================================

# Simulation parameters
set val(chan)       Channel/WirelessChannel
set val(prop)       Propagation/TwoRayGround
set val(netif)      Phy/WirelessPhy
set val(mac)        Mac/802_11
set val(ifq)        Queue/DropTail/PriQueue
set val(ll)         LL
set val(ant)        Antenna/OmniAntenna
set val(ifqlen)     50
set val(nn)         8
set val(rp)         AODV
set val(x)          1000
set val(y)          1000
set val(stop)       10.0

# ==================================================
# Create simulator
# ==================================================

set ns [new Simulator]

# Trace file
set tracefile [open out.tr w]
$ns trace-all $tracefile

# NAM file
set namfile [open out.nam w]
$ns namtrace-all-wireless $namfile $val(x) $val(y)

# ==================================================
# Create topology
# ==================================================

set topo [new Topography]
$topo load_flatgrid $val(x) $val(y)

create-god $val(nn)

# ==================================================
# Configure wireless nodes
# ==================================================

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

# ==================================================
# Create 8 nodes
# ==================================================

for {set i 0} {$i < $val(nn)} {incr i} {
    set n($i) [$ns node]
}

# ==================================================
# Assign node positions
# ==================================================

# AP1
$n(0) set X_ 250
$n(0) set Y_ 500
$n(0) set Z_ 0

# Station 1 (Source 1)
$n(1) set X_ 150
$n(1) set Y_ 500
$n(1) set Z_ 0

# Station 2 (Destination 2)
$n(2) set X_ 150
$n(2) set Y_ 600
$n(2) set Z_ 0

# AP2
$n(3) set X_ 650
$n(3) set Y_ 500
$n(3) set Z_ 0

# Station 3 (Source 2)
$n(4) set X_ 750
$n(4) set Y_ 500
$n(4) set Z_ 0

# Station 4 (Destination 1)
$n(5) set X_ 750
$n(5) set Y_ 600
$n(5) set Z_ 0

# Distribution system relay
$n(6) set X_ 450
$n(6) set Y_ 500
$n(6) set Z_ 0

# Additional station
$n(7) set X_ 250
$n(7) set Y_ 650
$n(7) set Z_ 0

# ==================================================
# Assign labels
# ==================================================

$n(0) label "AP1"
$n(1) label "STA1"
$n(2) label "STA2"
$n(3) label "AP2"
$n(4) label "STA3"
$n(5) label "STA4"
$n(6) label "DS"
$n(7) label "STA5"

# Initial positions in NAM
for {set i 0} {$i < $val(nn)} {incr i} {
    $ns initial_node_pos $n($i) 20
}

# ==================================================
# TCP CONNECTION 1: N1 -> N5
# ==================================================

set tcp0 [new Agent/TCP]
$tcp0 set packetSize_ 1000
$tcp0 set fid_ 1

$ns attach-agent $n(1) $tcp0

set sink0 [new Agent/TCPSink]
$ns attach-agent $n(5) $sink0

$ns connect $tcp0 $sink0

set ftp0 [new Application/FTP]
$ftp0 attach-agent $tcp0

# ==================================================
# TCP CONNECTION 2: N4 -> N2
# ==================================================

set tcp1 [new Agent/TCP]
$tcp1 set packetSize_ 1000
$tcp1 set fid_ 2

$ns attach-agent $n(4) $tcp1

set sink1 [new Agent/TCPSink]
$ns attach-agent $n(2) $sink1

$ns connect $tcp1 $sink1

set ftp1 [new Application/FTP]
$ftp1 attach-agent $tcp1

# ==================================================
# Start and stop FTP applications
# ==================================================

$ns at 1.0 "$ftp0 start"
$ns at 1.0 "$ftp1 start"

$ns at 9.0 "$ftp0 stop"
$ns at 9.0 "$ftp1 stop"

# ==================================================
# Finish procedure
# ==================================================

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

# ==================================================
# Run simulation
# ==================================================

$ns run
