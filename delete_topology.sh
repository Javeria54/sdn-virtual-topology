#!/bin/bash
# Remove only what create_topology.sh created.

echo "Deleting namespaces..."
for h in host1 host2 host3 host4; do
    ip netns delete "$h"
done
sleep 1

echo "Deleting switches..."
ovs-vsctl --if-exists del-br switch1
ovs-vsctl --if-exists del-br switch2

echo "Deleting the link between the switches..."
ip link delete s2-s1
