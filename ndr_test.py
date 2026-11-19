import sys
sys.path.insert(0, '/opt/trex/v3.08/automation/trex_control_plane/interactive')

from trex.stl.api import *
import time

PORTS      = [0, 1]
DURATION   = 20      # seconds per trial (use 60 for RFC 2544 compliant)
ITERATIONS = 50
THRESHOLD  = 500    # stop when search window < 500pps
PDR        = 0.5    # target packet drop rate percentage (0.0 for NDR)
LOW_PPS    = 450000
HIGH_PPS   = 1000000

RAMP_DURATION = 5
RAMP_STEPS    = 128
RAMP_MIN      = 100000

def measure_drop_rate(client, rate_pct, duration, rx_port, tx_port):
    # Blast at max rate for 5 seconds, then clear stats and continue blasting for the remainder of the duration
    # client.start(ports=[tx_port], mult=f"{rate_pct}pps", duration=duration)
    # time.sleep(5)
    # client.stop()
    # client.clear_stats() # Ignore the first 5 seconds of traffic to give NAPI time to ramp up (and switch to polling mode)
    # client.start(ports=[tx_port], mult=f"{rate_pct}pps", duration=duration-5)
    # time.sleep(duration-3)
    # client.stop(ports=[tx_port])

    # Ramp up to the target rate
    client.clear_stats()
    step_rate = (rate_pct - RAMP_MIN) / RAMP_STEPS
    client.start(ports=[tx_port], mult=f"{RAMP_MIN}pps", duration=duration)
    for i in range(RAMP_STEPS):
        time.sleep(RAMP_DURATION / RAMP_STEPS)
        new_rate = RAMP_MIN + step_rate * (i + 1)
        client.update(mult=f"{new_rate}pps")

    time.sleep(duration - RAMP_DURATION + 2)
    client.stop()

    stats = client.get_stats()
    tx = stats[tx_port]['opackets']
    rx = stats[rx_port]['ipackets']
    dropped = tx - rx
    drop_pct = (dropped / tx * 100) if tx > 0 else 100.0
    return drop_pct, tx, rx

def run_ndr(rx_port, tx_port, size, direction):
    c = STLClient(server='localhost')
    try:
        c.connect()
        c.reset(ports=PORTS)
        # # Need service mode on RX to reply to ARP requests (not anymore, I configured static ARP)
        # c.set_service_mode(ports=PORTS, enabled=False)
        # c.set_service_mode(ports=[rx_port], enabled=True)

        if size == "imix":
            c.add_profile("imix.py", ports=[tx_port], direction=direction)
        else:
            c.add_profile("single_size.py", ports=[tx_port], direction=direction, size=size)

        lo, hi = LOW_PPS, HIGH_PPS
        ndr = 0

        for i in range(ITERATIONS):
            mid = (lo + hi) / 2.0
            drop_pct, tx, rx = measure_drop_rate(c, mid, DURATION, rx_port, tx_port)

            print(f"[{i+1:2d}] {mid:6.2f}pps  TX={tx:,}  RX={rx:,}  drop={drop_pct:.4f}%")

            if drop_pct <= PDR:
                ndr = mid
                lo = mid
            else:
                hi = mid

            if (hi - lo) < THRESHOLD:
                print("Search converged.")
                break

        print(f"\n✓ NDR = {ndr:.2f}pps")

    finally:
        c.disconnect()

    return ndr

if __name__ == '__main__':
    results = {}

    for direction in [0, 1]:
        if direction == 0:
            tx_port = 0
            rx_port = 1
            dir_str = "dec"
        else:
            tx_port = 1
            rx_port = 0
            dir_str = "enc"
        print(f"=== Direction: {dir_str} ===")

        for size in [64, 72, 128, 256, 512, 1024, 1434, "imix"]:
            print(f"\n--- Packet Size: {size} bytes ---")
            ndr = run_ndr(rx_port, tx_port, size, direction)
            results[f"{dir_str},{size}"] = ndr

    print("\n=== Results ===")
    for key, value in results.items():
        print(f"{key}: {value} pps")
