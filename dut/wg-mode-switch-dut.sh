#!/usr/bin/env bash
# Switch the crypto mode of the WireGuard test tunnels wg0..wg<num_tunnels-1>.
#
# Usage: wg-mode-switch.sh <vanilla|inline|inline-emu> <num_tunnels>
#
#   vanilla     inline_en=0, encrypt/decrypt masks = all CPUs of NUMA node 0
#   inline      inline_en=1 (cpumasks are left untouched, inline mode ignores them)
#   inline-emu  inline_en=0, wg<i> gets a single CPU for both encrypt and decrypt,
#               taken in order from EMU_CPUS and wrapping around when exhausted

set -euo pipefail

# CPUs of the first NUMA node.
NODE0_CPUS="0-23,48-71"
# CPUs handed out one per tunnel in inline-emu mode, in this order. With the
# default, wg0..wg23 get CPUs 0..23 and wg24..wg47 get CPUs 48..71 (their SMT
# siblings); set it to "0-23" to wrap around to CPU 0 at wg24 instead.
EMU_CPUS="$NODE0_CPUS"

SYSFS_NET="${SYSFS_NET:-/sys/class/net}"

usage() {
	echo "Usage: $0 <vanilla|inline|inline-emu> <num_tunnels>" >&2
	exit 1
}

die() {
	echo "$0: $*" >&2
	exit 1
}

# Expand a CPU list such as "0-2,8" into "0 1 2 8".
expand_cpulist() {
	local range lo hi cpu out=()

	for range in ${1//,/ }; do
		lo=${range%-*}
		hi=${range#*-}
		for ((cpu = lo; cpu <= hi; cpu++)); do
			out+=("$cpu")
		done
	done
	echo "${out[@]}"
}

# Convert a CPU list into the hex format expected by cpumask_parse(): 32-bit
# words, most significant first, separated by commas.
cpulist_to_mask() {
	local cpu i max=0 words=() out=()

	for cpu in $(expand_cpulist "$1"); do
		i=$((cpu / 32))
		words[i]=$(( ${words[i]:-0} | (1 << (cpu % 32)) ))
		((i > max)) && max=$i
	done
	for ((i = max; i >= 0; i--)); do
		out+=("$(printf '%08x' "${words[i]:-0}")")
	done
	local IFS=,
	echo "${out[*]}"
}

write_attr() {
	local file="$SYSFS_NET/$1/$2"

	[[ -e $file ]] || die "$file does not exist (patched wireguard module not loaded?)"
	echo "$3" > "$file" 2>/dev/null || die "failed to write '$3' to $file"
}

[[ $# -eq 2 ]] || usage
mode=$1
num_tunnels=$2
[[ $num_tunnels =~ ^[1-9][0-9]*$ ]] || die "num_tunnels must be a positive integer"

case $mode in
vanilla | inline | inline-emu) ;;
*) usage ;;
esac

for ((t = 0; t < num_tunnels; t++)); do
	[[ -d $SYSFS_NET/wg$t ]] || die "interface wg$t does not exist"
done

node0_mask=$(cpulist_to_mask "$NODE0_CPUS")
read -r -a emu_cpus <<< "$(expand_cpulist "$EMU_CPUS")"

for ((t = 0; t < num_tunnels; t++)); do
	dev=wg$t
	case $mode in
	vanilla)
		# Set the masks before leaving inline mode, so queued crypto starts
		# out on the right CPUs.
		write_attr "$dev" encrypt_cpumask "$node0_mask"
		write_attr "$dev" decrypt_cpumask "$node0_mask"
		write_attr "$dev" inline_en 0
		;;
	inline)
		write_attr "$dev" inline_en 1
		;;
	inline-emu)
		mask=$(cpulist_to_mask "${emu_cpus[t % ${#emu_cpus[@]}]}")
		write_attr "$dev" encrypt_cpumask "$mask"
		write_attr "$dev" decrypt_cpumask "$mask"
		write_attr "$dev" inline_en 0
		;;
	esac
	printf '%-6s inline_en=%s encrypt_cpumask=%s decrypt_cpumask=%s\n' "$dev" \
		"$(< "$SYSFS_NET/$dev/inline_en")" \
		"$(< "$SYSFS_NET/$dev/encrypt_cpumask")" \
		"$(< "$SYSFS_NET/$dev/decrypt_cpumask")"
done
