#!/bin/bash

# Automates the execution of other scripts

# Configurations, values below should be configured for your setup
BLACKLIST="<PLACEHOLDER>"           # (Optional) Text file containing CIDR notation for IP filtering
FIREWALL="firewall-filter.sh"       # (Optional) Script for setting up IP filtering
PORTFOWD="port-forward.sh"          # Script for setting up port forwarding
PORTMON="traffic-log.sh"            # (Optional) Script for running tcpdump session
SCREEN_NAME="traffic-monitor"       # (Optional) Name of the screen session running tcpdump

usage() {
    echo "Usage: $0 {up|down}"
    exit 1
}

# Uncomment below for IP filtering
# Check if the file exists and is readable
# if [[ ! -f "$BLACKLIST" ]]; then
#     echo "Error: File '$BLACKLIST' not found."
#     exit 1
# fi

case "$1" in
    up)
        echo "Minecraft Port Forwarding setup"
        bash $PORTFOWD up
        # Uncomment below for IP filtering with the provided $BLACKLIST file
        # bash $FIREWALL block $BLACKLIST
        
        # Uncomment below for network capture with tcpdump
        # bash $PORTMON $SCREEN_NAME
        ;;
    
    down)
        echo "Remove Minecraft Port Fowarding setup"
        bash $PORTFOWD down

        # Uncomment below for IP filtering with the provided $BLACKLIST file
        # bash $FIREWALL unblock $BLACKLIST

        # Uncomment below for network capture with tcpdump
        # if screen -list | grep -q "\.${SCREEN_NAME}"; then
        #     screen -S "$SCREEN_NAME" -X quit
        #     echo "[*] Screen session '$SCREEN_NAME' stopped."
        # else
        #     echo "[*] No screen session '$SCREEN_NAME' found."
        # fi
        ;;
    *)
        usage
        ;;
esac