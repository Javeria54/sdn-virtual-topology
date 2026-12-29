#!/bin/bash
# Activate the ONOS applications used in this project.
# karaf/karaf is the ONOS default login: use it only in a local lab.
ONOS_IP="${ONOS_IP:-172.17.0.2}"

for app in openflow proxyarp fwd; do
    curl --user karaf:karaf -X POST \
        "http://${ONOS_IP}:8181/onos/v1/applications/org.onosproject.${app}/active"
    echo
    sleep 5
done
