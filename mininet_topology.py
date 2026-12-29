from mininet.net import Mininet
from mininet.topo import Topo
from mininet.log import setLogLevel, info
from mininet.cli import CLI
from argparse import ArgumentParser
from mininet.node import RemoteController, OVSSwitch


class SimpleTopology( Topo ):
    def build( self, k=2 ):
        """
        k = number of switches (variable)
        hosts = fixed 4: h1,h2 on first switch; h3,h4 on last switch
        """
        # 1) create k switches in a chain
        prev_sw = None
        switches = []
        for i in range(1, k+1):
            sw = self.addSwitch(f's{i}',  protocols='OpenFlow13')
            switches.append(sw)
            if prev_sw:
                self.addLink(prev_sw, sw)
            prev_sw = sw

        # 2) attach first two hosts to first switch
        h1 = self.addHost('h1', ip='10.0.0.1/24')
        self.addLink(h1, switches[0])
        h2 = self.addHost('h2', ip='10.0.0.2/24')
        self.addLink(h2, switches[0])

        # 3) attach last two hosts to last switch
        h3 = self.addHost('h3', ip='10.0.0.3/24')
        self.addLink(h3, switches[-1])
        h4 = self.addHost('h4', ip='10.0.0.4/24')
        self.addLink(h4, switches[-1])

if __name__ == '__main__':
    setLogLevel('info')

    # command-line parser for number of switches
    parser = ArgumentParser()
    parser.add_argument('--switches', '-k', type=int, default=2,
                        help='Number of switches (hosts always 4)')
    parser.add_argument('--controller-ip', default='172.17.0.2',
                        help='IP address of the ONOS controller')
    args = parser.parse_args()

    topo = SimpleTopology(k=args.switches)
    controller_port = 6653        # default ONOS port

    net = Mininet(topo=topo,
                  switch=OVSSwitch,
                  controller=RemoteController('c0', ip=args.controller_ip, port=controller_port))
    info('*** Starting network\n')
    net.start()

    info('*** Running pingAll test\n')
    net.pingAll()

    info('*** Running iperf between h1 and h3\n')
    h1 = net.get('h1')
    h3 = net.get('h3')
    h1.cmd('iperf -s &')
    print(h3.cmd('iperf -c 10.0.0.1 -t 5'))

    info('*** Dropping to Mininet CLI\n')
    CLI(net)

    info('*** Stopping network\n')
    net.stop()
