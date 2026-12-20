#===================================
#     Simulation parameters setup
#===================================
set val(stop)   30.0                         ;# time of simulation end

#===================================
#        Initialization
#===================================
#Create a ns simulator
set ns [new Simulator]

#Open the NS trace file
set tracefile [open out.tr w]
$ns trace-all $tracefile

#Open the NAM trace file
set namfile [open out.nam w]
$ns namtrace-all $namfile

#===================================
#        Nodes Definition
#===================================
#Create 4 nodes
set n0 [$ns node]
set n1 [$ns node]
set n2 [$ns node]
set n3 [$ns node]

#===================================
#        Links Definition
#===================================
#Create links between nodes
$ns duplex-link $n0 $n2 0.3Mb 10ms DropTail
$ns queue-limit $n0 $n2 5

$ns duplex-link $n1 $n2 0.4Mb 10ms DropTail
$ns queue-limit $n1 $n2 5

$ns duplex-link $n2 $n3 0.5Mb 10ms DropTail
$ns queue-limit $n2 $n3 5

#Give node positions (for NAM)
$ns duplex-link-op $n0 $n2 orient right-down
$ns duplex-link-op $n1 $n2 orient right-up
$ns duplex-link-op $n2 $n3 orient right

#===================================
#        Agents Definition
#===================================
#Setup a TCP connection
set tcp0 [new Agent/TCP]
$ns attach-agent $n0 $tcp0

set sink1 [new Agent/TCPSink]
$ns attach-agent $n3 $sink1

$ns connect $tcp0 $sink1
$tcp0 set packetSize_ 50

#Setup a UDP connection
set udp2 [new Agent/UDP]
$ns attach-agent $n1 $udp2

set null3 [new Agent/Null]
$ns attach-agent $n3 $null3

$ns connect $udp2 $null3
$udp2 set packetSize_ 50

#===================================
#        Applications Definition
#===================================
#Setup a FTP Application over TCP connection
set ftp0 [new Application/FTP]
$ftp0 attach-agent $tcp0
$ns at 0.5 "$ftp0 start"
$ns at 2.0 "$ftp0 stop"

#Setup a CBR Application over UDP connection
set cbr1 [new Application/Traffic/CBR]
$cbr1 attach-agent $udp2
$cbr1 set packetSize_ 1000
$cbr1 set rate_ 1.0Mb
$cbr1 set random_ null
$ns at 0.3 "$cbr1 start"
$ns at 2.0 "$cbr1 stop"

#===================================
#        Termination
#===================================
#Define a 'finish' procedure
proc finish {} {
    global ns tracefile namfile
    $ns flush-trace
    close $tracefile
    close $namfile
    exec nam out.nam &
    exit 0
}

$ns at $val(stop) "$ns nam-end-wireless $val(stop)"
$ns at $val(stop) "finish"
$ns at $val(stop) "puts \"done\" ; $ns halt"

#Run the simulation
$ns run
