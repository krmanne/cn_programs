# -----------------------------------------
# AODV Performance Analysis using AWK
# -----------------------------------------

BEGIN {
    sent = 0
    received = 0
    total_delay = 0
    total_bytes = 0

    first_send = -1
    first_receive = -1
    last_receive = 0

    print "----------------------------------"
    print "       AODV PERFORMANCE"
    print "----------------------------------"
}

# Extract CBR packet sequence number
function get_seq(    i, value) {
    for (i = 1; i <= NF; i++) {
        if ($i ~ /^\[[0-9]+\]$/) {
            value = $i
            gsub(/[\[\]]/, "", value)
            return value
        }
    }
    return -1
}

# Packet sent from application layer
$1 == "s" && $4 == "AGT" && $7 == "cbr" {
    seq = get_seq()

    if (seq >= 0) {
        send_time[seq] = $2
    }

    sent++

    if (first_send < 0) {
        first_send = $2
    }
}

# Packet received at application layer
$1 == "r" && $4 == "AGT" && $7 == "cbr" {
    seq = get_seq()

    received++
    total_bytes += $8

    if (first_receive < 0) {
        first_receive = $2
    }

    last_receive = $2

    if (seq >= 0 && (seq in send_time)) {
        total_delay += ($2 - send_time[seq])
        delay_count++
    }
}

END {
    lost = sent - received

    if (sent > 0) {
        pdr = (received / sent) * 100
    } else {
        pdr = 0
    }

    if (delay_count > 0) {
        avg_delay = (total_delay / delay_count) * 1000
    } else {
        avg_delay = 0
    }

    if (last_receive > first_receive) {
        throughput = (total_bytes * 8) / \
                     (last_receive - first_receive) / 1000
    } else {
        throughput = 0
    }

    print "Packets Sent          :", sent
    print "Packets Received      :", received
    print "Packets Lost          :", lost
    printf "Packet Delivery Ratio  : %.2f %%\n", pdr
    printf "Average End-to-End Delay: %.4f ms\n", avg_delay
    printf "Throughput             : %.2f Kbps\n", throughput

    print "----------------------------------"
}
