from trex_stl_lib.api import *
import argparse

# class STLS1(object):

#     def create_stream (self):
#         return STLStream(
#             packet =
#                     STLPktBuilder(
#                         pkt = Ether(src="1a:16:ed:6f:2e:ef", dst="02:00:00:00:00:01")/IP(src="10.0.4.2",dst="10.0.4.1")/
#                                 UDP(dport=12,sport=1027)/(22*'x')
#                     ),
#              mode = STLTXCont(pps=1),
#              flow_stats = STLFlowLatencyStats(pg_id=1))

#     def get_streams (self, tunables, **kwargs):
#         parser = argparse.ArgumentParser(description='Argparser for {}'.format(os.path.basename(__file__)),
#                                          formatter_class=argparse.ArgumentDefaultsHelpFormatter)
#         args = parser.parse_args(tunables)
#         # create 1 stream
#         return [ self.create_stream() ]


# # dynamic load - used for trex console or simulator
# def register():
#     return STLS1()

# ------------------------

from trex_stl_lib.api import *
import argparse

class STLLat(object):

    def __init__ (self):
        self.start_port = 2000

    def create_stream (self, size, vm, pps):
        # Create base packet and pad it to size
        base_pkt = Ether(src=self.src_mac, dst=self.dst_mac)/IP(src=self.src, dst=self.dst)/UDP(sport=2000)
        pad = max(0, size - len(base_pkt)) * 'x'

        pkt = STLPktBuilder(pkt = base_pkt/pad,
                            vm = vm)

        return STLStream(packet = pkt,
                         mode = STLTXCont(pps=pps),
                         flow_stats = STLFlowLatencyStats(pg_id=1))


    def get_streams(self, direction=0, num_ports=256, num_tunnels=1, size=78, pps=600000, **kwargs):
        parser = argparse.ArgumentParser(description='Argparser for {}'.format(os.path.basename(__file__)), 
                                         formatter_class=argparse.ArgumentDefaultsHelpFormatter)
        # args = parser.parse_args(tunables)

        if num_ports % num_tunnels != 0:
            raise ValueError("num_tunnels must be a factor of num_ports for ECMP to work properly")

        if direction == 0:
            self.src = "10.0.4.2"
            self.dst = "10.0.4.1"
            self.src_mac = "1a:16:ed:6f:2e:00"
            self.dst_mac = "1a:16:ed:6f:2e:00"
        else:
            self.src = "10.0.4.1"
            self.dst = "10.0.4.2"
            self.src_mac = "aa:34:07:cc:b4:00"
            self.dst_mac = "40:a6:b7:c7:c9:4c"

        # construct the base packet for the profile
        vm = STLVM()
        
        # define two vars (src and dst)
        vm.var(name="dst_port",min_value=self.start_port,max_value=self.start_port+num_ports-1,size=2,op="inc")
        
        # write them
        vm.write(fv_name="dst_port",pkt_offset="UDP.dport")

        if direction == 0:
            vm.var(name="dst_mac", min_value=1, max_value=num_tunnels, size=1, op="inc")
            vm.write(fv_name="dst_mac", pkt_offset="Ether.dst", offset_fixup=5)
        
        # fix checksum
        vm.fix_chksum()
        
        # create imix streams
        return self.create_stream(size, vm, pps)

# dynamic load - used for trex console or simulator
def register():
    return STLLat()

