# WireGuard testing framework for the paper "Optimizing WireGuard for Data Centre Scale"

### What's in here

- [vpp/](vpp/): exact version of VPP used on the TG/S during the experiments;
- [vpp-hw-steering-compatible.patch](vpp-hw-steering-compatible.patch): VPP patch file to support our HW-based receive flow steering. It inserts the clear-text packet flow hash into the outgoing source port;
- [dut/](dut/): scripts for configuration of the DUT;
- [vpp-configs/](vpp-configs/): scripts for the configuration of the TG/S:
    - Intended order is to run `setup-ports.sh` first, then `generate.sh`, and finally `run.sh` to start all VPP instances (1 for single-tunnel, n for multi-tunnel)
- [mlr_search.py](mlr_search.py) and [latency_test.py](latency_test.py): entry points for the UDP throughput and end-to-end latency tests. TCP goodput benchmarks were performed by manually invoking iperf3.