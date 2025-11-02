#!/bin/bash

# Add iptables entry for IP filtering

usage() {
    echo "Usage: $0 {block|unblock} <file>"
    exit 1
}

# Check if an argument was provided
if [[ $# -lt 2 ]]; then
    usage
fi

ACTION="$1"
FILE="$2"

# Check if the file exists and is readable
if [[ ! -f "$FILE" ]]; then
    echo "Error: File '$FILE' not found."
    exit 1
fi

case "$ACTION" in
    block)
        sudo ipset create blacklist hash:net hashsize 4096
        sudo iptables -I INPUT 1 -m set --match-set blacklist src -j DROP 
        sudo iptables -I FORWARD 1 -m set --match-set blacklist src -j DROP 

        # Read each IP/subnet from file
        while IFS= read -r ip; do
            # Skip empty lines and comments
            [[ -z "$ip" || "$ip" =~ ^# ]] && continue

            echo "[*] Blocking: $ip"
            sudo ipset add blacklist $ip

        done < "$FILE"
        ;;
    unblock)

        # Read each IP/subnet from file
        while IFS= read -r ip; do
            # Skip empty lines and comments
            [[ -z "$ip" || "$ip" =~ ^# ]] && continue

            echo "[*] Unblocking: $ip"
            
        done < "$FILE"
        sudo iptables -D INPUT -m set --match-set blacklist src -j DROP 
        sudo iptables -D FORWARD -m set --match-set blacklist src -j DROP 
        sudo ipset destroy blacklist
        ;;
    *)
        usage
        ;;
esac


