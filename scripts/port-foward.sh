#!/bin/bash

# Add iptable configurations for port forwarding

# Configurations, values below should be configured for your setup
PUB_IF="<PLACEHOLDER>"         # Interface connected to Internet
TUN_IF="<PLACEHOLDER>"         # Interface for tunnel
SRV_IP="<PLACEHOLDER>"         # IP address of host running Minecraft server
PORT="25565"                   # Port to forward

usage() {
    echo "Usage: $0 {up|down}"
    exit 1
}

start() {
    echo "[*] Enabling port forward to $SRV_IP:$PORT"

    # Enable IP forwarding for IPv4
    sudo sysctl -w net.ipv4.ip_forward=1

    # Modifying destination address
    sudo iptables -t nat -A PREROUTING -p tcp -i $PUB_IF --dport $PORT -j DNAT --to-destination $SRV_IP:$PORT
    sudo iptables -t nat -A PREROUTING -p udp -i $PUB_IF --dport $PORT -j DNAT --to-destination $SRV_IP:$PORT

    # Network masquerading
    sudo iptables -t nat -A POSTROUTING -o $TUN_IF -d $SRV_IP -j MASQUERADE

    # Accepting in/out traffic from tunnel to internet
    sudo iptables -A FORWARD -i $PUB_IF -o $TUN_IF -p tcp --dport $PORT -j ACCEPT
    sudo iptables -A FORWARD -i $TUN_IF -o $PUB_IF -p tcp --sport $PORT -j ACCEPT
    sudo iptables -A FORWARD -i $PUB_IF -o $TUN_IF -p udp --dport $PORT -j ACCEPT
    sudo iptables -A FORWARD -i $TUN_IF -o $PUB_IF -p udp --sport $PORT -j ACCEPT
}

stop() {
    echo "[*] Disabling port forward"

    sudo iptables -t nat -D PREROUTING -p tcp -i $PUB_IF --dport $PORT -j DNAT --to-destination $SRV_IP:$PORT
    sudo iptables -t nat -D PREROUTING -p udp -i $PUB_IF --dport $PORT -j DNAT --to-destination $SRV_IP:$PORT

    sudo iptables -t nat -D POSTROUTING -o $TUN_IF -d $SRV_IP -j MASQUERADE

    sudo iptables -D FORWARD -i $PUB_IF -o $TUN_IF -p tcp --dport $PORT -j ACCEPT
    sudo iptables -D FORWARD -i $TUN_IF -o $PUB_IF -p tcp --sport $PORT -j ACCEPT
    sudo iptables -D FORWARD -i $PUB_IF -o $TUN_IF -p udp --dport $PORT -j ACCEPT
    sudo iptables -D FORWARD -i $TUN_IF -o $PUB_IF -p udp --sport $PORT -j ACCEPT
}

# === Main ===
case "$1" in
    up)
        start
        ;;
    down)
        stop
        ;;
    *)
        usage
        ;;
esac
