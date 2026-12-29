#!/bin/bash

# Create namespaces
ip netns add host1
echo "Namespace host1 created."
ip netns add host2
echo "Namespace host2 created."
ip netns add host3
echo "Namespace host3 created."
ip netns add host4
echo "Namespace host4 created."

# Create OVS bridges
ovs-vsctl add-br switch1
echo "Switch switch1 created."
ovs-vsctl add-br switch2
echo "Switch switch2 created."

# Host 1 setup
ip link add veth-h1 type veth peer name veth-s1-h1
ip link set veth-h1 netns host1
ovs-vsctl add-port switch1 veth-s1-h1
ip link set veth-s1-h1 up
ip netns exec host1 ip addr add 10.0.0.1/24 dev veth-h1
ip netns exec host1 ip link set dev veth-h1 up
ip netns exec host1 ip link set lo up

echo "Host1 connected to switch1."

# Host 2 setup
ip link add veth-h2 type veth peer name veth-s1-h2
ip link set veth-h2 netns host2
ovs-vsctl add-port switch1 veth-s1-h2
ip link set veth-s1-h2 up
ip netns exec host2 ip addr add 10.0.0.2/24 dev veth-h2
ip netns exec host2 ip link set dev veth-h2 up
ip netns exec host2 ip link set lo up

echo "Host2 connected to switch1."

# Host 3 setup
ip link add veth-h3 type veth peer name veth-s2-h3
ip link set veth-h3 netns host3
ovs-vsctl add-port switch2 veth-s2-h3
ip link set veth-s2-h3 up
ip netns exec host3 ip addr add 10.0.0.3/24 dev veth-h3
ip netns exec host3 ip link set dev veth-h3 up
ip netns exec host3 ip link set lo up

echo "Host3 connected to switch2."

# Host 4 setup
ip link add veth-h4 type veth peer name veth-s2-h4
ip link set veth-h4 netns host4
ovs-vsctl add-port switch2 veth-s2-h4
ip link set veth-s2-h4 up
ip netns exec host4 ip addr add 10.0.0.4/24 dev veth-h4
ip netns exec host4 ip link set dev veth-h4 up
ip netns exec host4 ip link set lo up

echo "Host4 connected to switch2."

# Connecting switches
ip link add s1-s2 type veth peer name s2-s1
ovs-vsctl add-port switch1 s1-s2
ovs-vsctl add-port switch2 s2-s1
ip link set s1-s2 up
ip link set s2-s1 up

echo "Switch1 and Switch2 interconnected."

# Testing connectivity
echo
echo "Testing connectivity from Host1:"
ip netns exec host1 ping -c 3 10.0.0.2
ip netns exec host1 ping -c 3 10.0.0.3
ip netns exec host1 ping -c 3 10.0.0.4

