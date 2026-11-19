import iperf3
import time

results = {}
for dir in ["dec", "enc"]:
    for streams in [1, 2, 4, 8, 16, 32]:
        client = iperf3.Client()
        client.bind_address = "10.0.4.2"
        client.server_hostname = "10.0.4.1"
        client.duration = 15

        client.reverse = (dir == "enc")
        client.num_streams = streams

        print(f"{dir}, {streams} stream(s): ", end="", flush=True)
        res = client.run()

        results[f"{dir},{streams}"] = res.sent_bps / 10**9
        print(f"✓ {res.sent_bps / 10**9:.2f} Gbps")
        del client

print("\n=== Results ===")
for key, value in results.items():
    print(f"{key}: {value} Gbps")
