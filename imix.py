from trex_stl_lib.api import *
import argparse

class STLImix(object):

    def __init__ (self):
        self.start_port = 2000

        # default IMIX properties
        self.imix_table = [ {'size': 64,   'pct': 58.3},
                            {'size': 590,  'pct': 33.3},
                            {'size': 1434, 'pct': 8.3} ]
        # self.imix_table = [ {'size': 64,   'pct': 0.1},
        #                     {'size': 590,  'pct': 0.1},
        #                     {'size': 1434, 'pct': 100} ]


    def create_stream (self, size, pct, vm):
        # Create base packet and pad it to size
        base_pkt = Ether(src=self.src_mac, dst=self.dst_mac)/IP(src=self.src, dst=self.dst)/UDP(sport=2000)
        pad = max(0, size - len(base_pkt)) * 'x'

        pkt = STLPktBuilder(pkt = base_pkt/pad,
                            vm = vm)

        return STLStream(packet = pkt,
                         mode = STLTXCont(percentage = pct))


    def get_streams(self, direction=1, num_ports=256, num_tunnels=1, **kwargs):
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
        return [self.create_stream(x['size'], x['pct'], vm) for x in self.imix_table]



# dynamic load - used for trex console or simulator
def register():
    return STLImix()
