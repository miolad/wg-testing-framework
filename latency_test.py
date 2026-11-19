import argparse
import sys
sys.path.insert(0, '/opt/trex/v3.08/automation/trex_control_plane/interactive')

from trex.stl.api import *
import time

PORTS      = [0, 1]
DURATION   = 30      # seconds per trial
WARMUP     = 5       # seconds to ignore at the start of the trial

def parse_args():
    parser = argparse.ArgumentParser(description="Run MLR search for WireGuard throughput tests.")
    parser.add_argument(
        "--num-tunnels",
        "--num_tunnels",
        dest="num_tunnels",
        type=int,
        default=1,
        help="Number of WireGuard tunnels (default: 1).",
    )
    return parser.parse_args()

def measure_latency(client, tx_port):
    client.start(ports=[tx_port], duration=DURATION+WARMUP)
    time.sleep(WARMUP)
    client.clear_stats() # Ignore the first WARMUP seconds of traffic
    time.sleep(DURATION + 2)
    client.stop()

    stats = client.get_stats()
    lat = stats["latency"][1]["latency"]["average"]
    jitter = stats["latency"][1]["latency"]["jitter"]

    return lat, jitter

def run_test(tx_port, rate, direction, num_tunnels):
    c = STLClient(server='localhost')
    try:
        c.connect()
        c.reset(ports=PORTS)

        c.add_profile("latency.py", ports=[tx_port], direction=direction, pps=rate, num_tunnels=num_tunnels)
        lat, jitter = measure_latency(c, tx_port)

    finally:
        c.disconnect()

    return lat, jitter

if __name__ == '__main__':
    args = parse_args()
    num_tunnels = args.num_tunnels
    print(f"Running latency tests with num_tunnels={num_tunnels}")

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

        # for rate in [1000, 10000, 100000, 200000, 400000, 600000, 1000000, 2000000]:
        for rate in [400000]:
            print(f"\n--- Rate: {rate} pps ---")
            lat, jitter = run_test(tx_port, rate, direction, num_tunnels)
            results[f"{dir_str},{rate}"] = (lat, jitter)

    print("\n=== Results ===")
    for key, (lat, jitter) in results.items():
        print(f"{key}: Latency = {lat}, Jitter = {jitter}")