#!/bin/bash

# Logs incoming traffic on specified port using tcpdump

DIR="./logs"                        # Location for log files to be stored
PORT=25565                          # Port to monitor incoming internet traffic on
EXCLUDED="<PLACEHOLDER>"            # Filter out returning network traffic
NAME="$1"                           # Name of screen session, passed in on execution

usage() {
    echo "Usage: $0 <name>"
    exit 1
}

if [[ $# -lt 1 ]]; then
    usage
fi

CMD="sudo tcpdump -i enp0s6 dst port $PORT and not src net $EXCLUDED -G 3600 -C 100 -w ${DIR}/traffic-%Y-%m-%d_%H-%M-%S.pcap -n -Z $USER"

mkdir -p "$DIR"

# Check if screen session already exists
if screen -list | grep -q "\.${NAME}"; then
    echo "[*] Screen session '$NAME' is already running. Exiting."
    exit 0
fi

screen -dmS "$NAME" bash -c "$CMD"
echo "[*] Started screen session '$NAME'"
