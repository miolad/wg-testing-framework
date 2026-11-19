#!/bin/bash
# tx_pps.sh - show live packet rates for one or two VPP interfaces
# Usage:
#   ./tx_pps.sh eth1 [tx] [interval_seconds]
#   ./tx_pps.sh eth1 tx eth2 rx [interval_seconds]

IFACE1="eth1"
DIR1="tx"
IFACE2=""
DIR2=""
INTERVAL="1"
INSTANCE=""

is_number() {
    [[ "$1" =~ ^[0-9]+$ ]]
}

usage() {
    cat <<EOF
Usage: ./vpp-watch-tx-rate.sh [-i instance] [iface1 [tx|rx] [iface2 [tx|rx] [interval]]]
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -i)
            if [[ $# -lt 2 ]] || ! is_number "$2"; then
                echo "error: -i requires a numeric argument" >&2
                exit 1
            fi
            INSTANCE="$2"
            shift 2
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            break
            ;;
    esac
done

case $# in
    0)
        ;;
    1)
        IFACE1="$1"
        ;;
    2)
        IFACE1="$1"
        if is_number "$2"; then
            INTERVAL="$2"
        else
            DIR1="$2"
        fi
        ;;
    3)
        IFACE1="$1"
        DIR1="$2"
        INTERVAL="$3"
        ;;
    4)
        IFACE1="$1"
        DIR1="$2"
        IFACE2="$3"
        DIR2="$4"
        ;;
    *)
        IFACE1="$1"
        DIR1="$2"
        IFACE2="$3"
        DIR2="$4"
        INTERVAL="$5"
        ;;
esac
VPPCTL_BIN=/home/miolad/wg-testing-framework/vpp/build-root/install-vpp-native/vpp/bin/vppctl
VPPCTL=("$VPPCTL_BIN")
if [[ -n "$INSTANCE" ]]; then
    VPPCTL+=( -s "/run/vpp/cli${INSTANCE}.sock" )
fi

get_packets() {
    local iface="$1"
    local dir="$2"

    "${VPPCTL[@]}" show int "$iface" | awk -v iface="$iface" -v dir="$dir" '
        index($0, iface) == 1 { found=1 }
        found && $0 ~ dir " packets" { print $NF; exit }
    '
}

get_packets_from_snapshot() {
    local snapshot="$1"
    local iface="$2"
    local dir="$3"

    awk -v iface="$iface" -v dir="$dir" '
        index($0, iface) == 1 { found=1 }
        found && $0 ~ dir " packets" { print $NF; exit }
    ' <<<"$snapshot"
}

get_snapshot() {
    "${VPPCTL[@]}" show int
}

sanitize() {
    # strip anything non-digit; default to 0 if empty
    local val
    val=$(echo "$1" | tr -dc '0-9')
    echo "${val:-0}"
}

if [[ -n "$IFACE2" && -n "$DIR2" ]]; then
    snapshot=$(get_snapshot)
    prev1=$(sanitize "$(get_packets_from_snapshot "$snapshot" "$IFACE1" "$DIR1")")
    prev2=$(sanitize "$(get_packets_from_snapshot "$snapshot" "$IFACE2" "$DIR2")")
else
    prev1=$(sanitize "$(get_packets "$IFACE1" "$DIR1")")
    prev2=""
fi

while true; do
    sleep "$INTERVAL"
    if [[ -n "$IFACE2" && -n "$DIR2" ]]; then
        snapshot=$(get_snapshot)
        curr1=$(sanitize "$(get_packets_from_snapshot "$snapshot" "$IFACE1" "$DIR1")")
        curr2=$(sanitize "$(get_packets_from_snapshot "$snapshot" "$IFACE2" "$DIR2")")

        delta1=$((curr1 - prev1))
        pps1=$((delta1 / INTERVAL))
        delta2=$((curr2 - prev2))
        pps2=$((delta2 / INTERVAL))
        diff=$((pps1 - pps2))

        printf "%s  %s/%s: %d pps  %s/%s: %d pps  diff: %d pps\n" \
            "$(date +%T)" "$IFACE1" "$DIR1" "$pps1" "$IFACE2" "$DIR2" "$pps2" "$diff"
        prev2=$curr2
    else
        curr1=$(sanitize "$(get_packets "$IFACE1" "$DIR1")")

        delta1=$((curr1 - prev1))
        pps1=$((delta1 / INTERVAL))

        printf "%s  %s: %d pps\n" "$(date +%T)" "$DIR1" "$pps1"
    fi

    prev1=$curr1
done
