import argparse
import sys
sys.path.insert(0, '/opt/trex/v3.08/automation/trex_control_plane/interactive')
from trex.stl.api import *
import time
from MLRsearch import AbstractMeasurer, Config, MeasurementResult, MultipleLossRatioSearch, SearchGoal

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

class TRexMeasurer(AbstractMeasurer):
    def __init__(self, client, size: str, direction: int = 0, num_tunnels: int = 1):
        super().__init__()
        self.direction = direction
        if direction == 0:
            self.rx_port = 1
            self.tx_port = 0
        else:
            self.rx_port = 0
            self.tx_port = 1

        self.c = client
        self.c.reset(ports=[0, 1])
        self.c.clear_stats()
        if size == "imix":
            self.c.add_profile("imix.py", ports=[self.tx_port], direction=direction, num_tunnels=num_tunnels)
        else:
            self.c.add_profile("single_size.py", ports=[self.tx_port], direction=direction, size=size, num_tunnels=num_tunnels)
        self.c.start(ports=[self.tx_port], mult="1pps")

    def measure(self, intended_duration, intended_load):
        self.c.update(mult=f"{intended_load}pps")
        # self.c.clear_stats()
        start_stats = self.c.get_stats()
        start = time.perf_counter()
        # self.c.start(ports=[self.tx_port], mult=f"{intended_load}pps", duration=intended_duration)
        time.sleep(intended_duration)
        end_stats = self.c.get_stats()
        end = time.perf_counter()
        offered_duration = end - start
        offered_count = intended_load * offered_duration
        forwarding_count = end_stats[self.rx_port]['ipackets'] - start_stats[self.rx_port]['ipackets']
        offered_count_stats = end_stats[self.tx_port]['opackets'] - start_stats[self.tx_port]['opackets']
        # self.c.stop()
        # stats = self.c.get_stats()
        # tx = stats[self.tx_port]['opackets']
        # rx = stats[self.rx_port]['ipackets']

        lr = 100*(1 - forwarding_count / offered_count_stats)
        color = "\033[91m" if lr > 0.5 else "\033[92m"
        print(f"Duration (intended/offered): {intended_duration:.2f}/{offered_duration:.2f} s, "
              f"Packets (intended/offered/stats): {intended_load*intended_duration:.2f}/{offered_count:.2f}/{offered_count_stats:.2f} pkts, "
              f"Forwarded: {forwarding_count:.2f} pkts, "
              f"Loss ratio: {color}{lr:.2f} %\033[0m")

        return MeasurementResult(
            intended_duration,
            intended_load,
            offered_count=offered_count_stats,
            forwarding_count=forwarding_count,
            offered_duration=offered_duration
        )
    
goal = SearchGoal(
    loss_ratio=0.005, # 0.5%
    # exceed_ratio=0.3,
    initial_trial_duration=1,
    final_trial_duration=1,
    duration_sum=21,
    preceding_targets=4,
    expansion_coefficient=4
)
max_load = 100000000
config = Config(
    goals=[goal],
    min_load=400000,
    max_load=max_load,
    warmup_duration=3
)
controller = MultipleLossRatioSearch(config)

if __name__ == '__main__':
    args = parse_args()
    num_tunnels = args.num_tunnels
    print(f"Running search with num_tunnels={num_tunnels}")

    client = STLClient(server="localhost")
    try:
        client.connect()
        results = {}

        for direction in [0, 1]:
            dir_str = "dec" if direction == 0 else "enc"
            print(f"=== Direction: {dir_str} ===")

            # for size in [64, 128, 256, 512, 1024, 1434, "imix"]:
            for size in ["imix"]:
                print(f"\n--- Packet Size: {size} bytes ---")
                if size == "imix":
                    avg_pkt_size = 352.804
                else:
                    avg_pkt_size = size
                new_max_load = min(max_load, 1e11 / ((avg_pkt_size + 24) * 8)) # No clue where the 24 is coming from (it's not even exact, TRex usually is fine producing slightly more)
                print(f"Setting max load to {new_max_load:.2f} pps based on average packet size of {avg_pkt_size:.2f} bytes")
                controller.config.max_load = new_max_load
                res = controller.search(
                    measurer=TRexMeasurer(client, size=size, direction=direction, num_tunnels=num_tunnels)
                )
                ct = float(res[goal].conditional_throughput)
                results[f"{dir_str},{size}"] = ct
                print(f"✓ NDR = {ct:.2f}pps")
    finally:
        client.disconnect()

    print("\n=== Results ===")
    for key, value in results.items():
        print(f"{key}: {value} pps")
