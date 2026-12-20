BEGIN {
    print "Flow\tSent\tReceived\tLost\tLoss (%)"
}

# Count transmitted packets
$1 == "+" && $5 == "tcp" {
    sent[$8, $12] = 1
}

# Count packets received at the common receiver
$1 == "r" && $5 == "tcp" && $4 == 3 {
    received[$8, $12] = 1
}

END {
    for (fid = 1; fid <= 2; fid++) {
        s = 0
        r = 0

        for (key in sent) {
            split(key, a, SUBSEP)
            if (a[1] == fid) s++
        }

        for (key in received) {
            split(key, a, SUBSEP)
            if (a[1] == fid) r++
        }

        lost = s - r
        loss = (s > 0) ? lost * 100.0 / s : 0

        printf "%d\t%d\t%d\t%d\t%.2f%%\n", fid, s, r, lost, loss
    }
}
