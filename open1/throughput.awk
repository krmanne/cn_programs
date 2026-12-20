BEGIN {
    print "Flow\tThroughput (Mbps)"
}

# Count only packets received at the final receiver (node 3)
$1 == "r" && $5 == "tcp" && $4 == 3 {
    fid = $8

    bytes[fid] += $6

    if (count[fid] == 0)
        start[fid] = $2

    end[fid] = $2
    count[fid]++
}

END {
    for (fid = 1; fid <= 2; fid++) {
        duration = end[fid] - start[fid]

        if (duration > 0) {
            throughput = (bytes[fid] * 8) / (duration * 1000000)
            printf "%d\t%.4f\n", fid, throughput
        }
    }
}
