# TCP Congestion Control Simulation
# 2 Senders, 1 Router, 1 Receiver

set val(stop) 10.0

# Configuration
set tcpType1 TCP
set tcpType2 TCP/Reno
set queueType DropTail

# Initialize simulator
set ns [new Simulator]

set tracefile [open out.tr w]
set namfile [open out.nam w]

$ns trace-all $tracefile
$ns namtrace-all $namfile

# Configure RED
if {$queueType == "RED"} {
    Queue/RED set thresh_ 5
    Queue/RED set maxthresh_ 15
    Queue/RED set q_weight_ 0.002
}

# Create nodes
set s1 [$ns node]
set s2 [$ns node]
set router [$ns node]
set receiver [$ns node]

# Connect senders to router
$ns duplex-link $s1 $router 10Mb 10ms DropTail
$ns duplex-link $s2 $router 10Mb 10ms DropTail

# Shared bottleneck
$ns duplex-link $router $receiver 1Mb 20ms $queueType

if {$queueType == "DropTail"} {
    $ns queue-limit $router $receiver 20
}

# NAM layout
$ns duplex-link-op $s1 $router orient right-down
$ns duplex-link-op $s2 $router orient right-up
$ns duplex-link-op $router $receiver orient right

# TCP Flow 1
set tcp1 [new Agent/$tcpType1]
$tcp1 set fid_ 1
$tcp1 set packetSize_ 1000
$tcp1 set window_ 50

set sink1 [new Agent/TCPSink]

$ns attach-agent $s1 $tcp1
$ns attach-agent $receiver $sink1
$ns connect $tcp1 $sink1

set ftp1 [new Application/FTP]
$ftp1 attach-agent $tcp1

# TCP Flow 2
set tcp2 [new Agent/$tcpType2]
$tcp2 set fid_ 2
$tcp2 set packetSize_ 1000
$tcp2 set window_ 50

set sink2 [new Agent/TCPSink]

$ns attach-agent $s2 $tcp2
$ns attach-agent $receiver $sink2
$ns connect $tcp2 $sink2

set ftp2 [new Application/FTP]
$ftp2 attach-agent $tcp2

# Start and stop flows
$ns at 0.1 "$ftp1 start"
$ns at 1.0 "$ftp2 start"

$ns at 9.5 "$ftp1 stop"
$ns at 9.5 "$ftp2 stop"

# Finish simulation
proc finish {} {
    global ns tracefile namfile

    $ns flush-trace
    close $tracefile
    close $namfile

    puts "Simulation completed."
    exit 0
}

$ns at $val(stop) "finish"
$ns run
