# ==========================================
# ESS Performance Analysis
# ==========================================

BEGIN {
    sent1 = 0
    recv1 = 0
    bytes1 = 0

    sent2 = 0
    recv2 = 0
    bytes2 = 0

    first_send1 = -1
    first_send2 = -1

    last_recv1 = 0
    last_recv2 = 0

    drops = 0
}

# ==========================================
# TCP packets sent
# ==========================================

$1 == "s" && $4 == "AGT" && $7 == "tcp" {

    if ($3 == "_1_") {
        sent1++

        if (first_send1 < 0)
            first_send1 = $2
    }

    if ($3 == "_4_") {
        sent2++

        if (first_send2 < 0)
            first_send2 = $2
    }
}

# ==========================================
# TCP packets received
# ==========================================

$1 == "r" && $4 == "AGT" && $7 == "tcp" {

    if ($3 == "_5_") {
        recv1++
        bytes1 += $8
        last_recv1 = $2
    }

    if ($3 == "_2_") {
        recv2++
        bytes2 += $8
        last_recv2 = $2
    }
}

# ==========================================
# Packet drops
# ==========================================

$1 == "d" {
    drops++
}

# ==========================================
# Calculate performance
# ==========================================

END {

    lost1 = sent1 - recv1
    lost2 = sent2 - recv2

    if (sent1 > 0)
        pdr1 = (recv1 / sent1) * 100
    else
        pdr1 = 0

    if (sent2 > 0)
        pdr2 = (recv2 / sent2) * 100
    else
        pdr2 = 0

    duration1 = last_recv1 - first_send1
    duration2 = last_recv2 - first_send2

    if (duration1 > 0)
        throughput1 = (bytes1 * 8) / (duration1 * 1000000)
    else
        throughput1 = 0

    if (duration2 > 0)
        throughput2 = (bytes2 * 8) / (duration2 * 1000000)
    else
        throughput2 = 0

    print "\n======================================"
    print "       ESS PERFORMANCE RESULTS"
    print "======================================"

    print "\nConnection 1: N1 -> N5"

    print "Packets Sent     :", sent1
    print "Packets Received :", recv1
    print "Packets Lost     :", lost1

    printf "PDR              : %.2f %%\n", pdr1
    printf "Throughput       : %.4f Mbps\n", throughput1

    print "\nConnection 2: N4 -> N2"

    print "Packets Sent     :", sent2
    print "Packets Received :", recv2
    print "Packets Lost     :", lost2

    printf "PDR              : %.2f %%\n", pdr2
    printf "Throughput       : %.4f Mbps\n", throughput2

    print "\nTotal packet drops:", drops

    print "======================================"
}
