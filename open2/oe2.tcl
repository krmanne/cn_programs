# AODV Routing Protocol Simulation using NS-2

# Create Simulator
set ns [new Simulator]

# Trace files
set tracefile [open out.tr w]
$ns trace-all $tracefile

set namfile [open out.nam w]
$ns namtrace-all-wireless $namfile 500 500

# Create wireless topology
set topo [new Topography]
$topo load_flatgrid 500 500

# Create God object
create-god 4

# Configure wireless nodes
$ns node-config \
    -adhocRouting AODV \
    -llType LL \
    -macType Mac/802_11 \
    -ifqType Queue/DropTail/PriQueue \
    -ifqLen 50 \
    -antType Antenna/OmniAntenna \
    -propType Propagation/TwoRayGround \
    -phyType Phy/WirelessPhy \
    -channelType Channel/WirelessChannel \
    -topoInstance $topo \
    -agentTrace ON \
    -routerTrace ON \
    -macTrace ON \
    -movementTrace ON

# Create four nodes
set n0 [$ns node]
set n1 [$ns node]
set n2 [$ns node]
set n3 [$ns node]

# Initial node positions
$n0 set X_ 50
$n0 set Y_ 250
$n0 set Z_ 0

$n1 set X_ 150
$n1 set Y_ 250
$n1 set Z_ 0

$n2 set X_ 250
$n2 set Y_ 250
$n2 set Z_ 0

$n3 set X_ 350
$n3 set Y_ 250
$n3 set Z_ 0

# Define node positions for NAM
$ns initial_node_pos $n0 20
$ns initial_node_pos $n1 20
$ns initial_node_pos $n2 20
$ns initial_node_pos $n3 20

# Create UDP agent at source
set udp [new Agent/UDP]
$ns attach-agent $n0 $udp

# Create Null agent at destination
set null [new Agent/Null]
$ns attach-agent $n3 $null

# Connect agents
$ns connect $udp $null

# Create CBR traffic
set cbr [new Application/Traffic/CBR]
$cbr set packetSize_ 512
$cbr set interval_ 0.5
$cbr attach-agent $udp

# Start and stop transmission
$ns at 1.0 "$cbr start"
$ns at 9.0 "$cbr stop"

# Finish simulation
proc finish {} {
    global ns tracefile namfile

    $ns flush-trace
    close $tracefile
    close $namfile

    puts "AODV Simulation Completed!"
    puts "Trace file: out.tr"
    puts "NAM file: out.nam"

    exec nam out.nam &
    exit 0
}

$ns at 10.0 "finish"

# Run simulation
$ns run
