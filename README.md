# Port Fowarding a Minecraft Server Behind a VPS

## Introduction
This repository contains the documentation and config files for how I port forward a Minecraft server behind a Virtual Private Server (VPS). Configurations outlined here are only on the VPS.

![A diagram showing how data comes in from the internet to the VPS, which then travels to the home server through Wireguard, and back out the same way](img/network-illustration.jpg)
The Minecraft server is exposed to the internet through the VPS. All incoming internet traffic for Minecraft is be destined to the VPS, which forwards it to a Minecraft server running on another computer (a home server for my case, and what is used for this example). To be explicit: only Minecraft traffic is forwarded, all other network traffic is blocked either through firewalls configured in front of the VPS, or is filtered out by the VPS itself and is not sent over the Wireguard connection.

To connect to the Minecraft server externally, a client only requires the public IP address of the VPS. If you're running the Minecraft server on a home computer, you do not need to expose the public IP address of your home network. The home computer communicates to the VPS through a Wireguard connection.

## Disclaimers
This is not a beginner's guide, the details outlined here assume basic knowledge on firewalls and shell scripting in Linux.

The network diagram I've provided is extremely watered down for simplicity's sake, simplicity for me to create in Google Drawings, and does not illustrate all of what is documented here.

The entire setup documented here is what I used for my configuration. The documentation and configurations I've provided on here are for future reference to myself or anyone else who wants to set up something similar to what is provided here.

No information will be provided for setting up a Wireguard server between the VPS and the home server because it is not the only option for this application. All that is needed is being able to communicate between the VPS and the Minecraft server (securely or not is up to you). Wireguard is just an example and is what I personally used.

Not all network traffic needs to be forwarded between the VPS and the home server. Only necessary traffic across the Minecraft server port is needed.

## Table of Contents
- [Introduction](#introduction)
- [Disclaimers](#disclaimers)
- [Table of Contents](#table-of-contents)
- [Requirements](#requirements)
- [Steps for Configuration](#steps-for-configuration)
    - [Step 1](#step-1-allow-incoming-traffic-on-the-minecraft-server-port)
    - [Step 2](#step-2-enable-ip-forwarding)
    - [Step 3](#step-3-rewrite-destination-ip)
    - [Step 4](#step-4-masquerade-network-traffic)
    - [Step 5](#step-5-accept-traffic-from-wireguard-tunnel)
    - [Step 6](#step-6-optional-filter-incoming-traffic) (Optional)
- [Usage](#usage)
    - [`firewall-filter.sh`](#firewall-filtersh-optional) (Optional)
    - [`port-forward.sh`](#port-forwardsh)
    - [`setup.sh`](#setupsh)
    - [`traffic-log.sh`](#traffic-logsh-optional) (Optional)
- [Limitations](#limitations)

## Requirements
While the provided shell scripts should work for most Linux distros, I've only tested and used them on a Debian-based host operating system. For clarification the following requirements should be met:
- `bash` interpreter
- `iptables` support along with its companion package `ipset`
- `sudo` package should be installed and configured
- (Optional) `screen` package for running multiple terminal sessions in one window
- (Optional) `tcpdump` package for capturing network traffic

## Steps for Configuration
The steps below are not in any particular order, I just broke them down and listed them in this way for explanation.
1. Allow incoming traffic on the Minecraft server port
2. Enable IP forwarding on the VPS
3. Rewrite destination IP to the IP address of the home server on the Wireguard tunnel
4. Masquerade network traffic such that it appears from the VPS instead of the internet
5. Accept incoming and outgoing traffic from the Wireguard VPN to the internet
6. (Optional) Filter incoming traffic to block bots & internet scrapers

### Step 1: Allow Incoming Traffic on the Minecraft Server Port
Typically there is a firewall between the VPS and the internet for most cloud providers (Oracle Cloud, Google Cloud Platform, Amazon Web Services, etc.) that do not allow outside traffic to pass unless an explicit rule is created to allow it.

I will not go into any detail since the process differs for which provider you use, but the general outline is that you will need a firewall rule that accepts traffic from any source and any port with the destination to the Minecraft server port (`25565/tcp` & `25565/udp` by default).

### Step 2: Enable IP Forwarding
This step may or may not be needed depending on the host operating system that the VPS runs on. Since mine is running on Debian I needed to enable this feature, as do most Linux distributions.

You can check if IP forwarding for IPv4 is enabled with:
```
# cat /proc/sys/net/ipv4/ip_forward
```
Returning `0` means it is disabled. It can be enabled with:
```
# echo 1 > /proc/sys/net/ipv4/ip_forward
```
Or
```
# sysctl -w net.ipv4.ip_forward=1
```
These changes are not persistent across reboots. There is a way to but that will not be explained here.

### Step 3: Rewrite destination IP
This steps modifies incoming network traffic on the Minecraft port for it to be routed through the Wireguard tunnel. The destination IP address is modified to the home server in the tunnel.

### Step 4: Masquerade Network Traffic
This step further modifies incoming network traffic on the Minecraft port for the home server to know how to route traffic back to the VPS. It applies to outbound traffic from the VPS through the Wireguard tunnel to show that the source has come from the VPS instead of the internet.

On the home server, the internet traffic will look as if it originated from the VPS instead of an outside client. Thus, you will not be able to monitor original source IP addresses from the home server, this will have to be done on the VPS instead.

### Step 5: Accept Traffic from Wireguard Tunnel
Firewall rules are needed for incoming and outgoing traffic from the Wireguard tunnel back out to the internet.

### Step 6: (Optional) Filter Incoming Traffic
In this configuration the Minecraft server is fully exposed to the internet, any client can attempt to connect to the server regardless of its intentions. This can be partially solved by enabling whitelist on the Minecraft server. Additionally, IP filtering would be another possible solution that I used.

Since all inbound network traffic must go through the VPS, extra firewall rules can be created to filter out certain network traffic from specific IP addresses, i.e. traffic from known bot IPs. While I didn't bother automating this step, the scripts I've created allow for blocking specific IP addresses and ranges using CIDR notation when given a list of CIDR values.

## Usage
Provided are three shell scripts to be used with majority of Linux distros, provided the requirements listed [here](#requirements) are met.

### [`firewall-filter.sh`](scripts/firewall-filter.sh) (Optional)
```
Usage: firewall-filter.sh {block|unblock} <file>
```
This script requires a readable text file in the same directory containing CIDR notation for various source IP addresses to drop incoming network packets of.

It drops any and all network traffic from specified IP addresses in the CIDR range, not just on the Minecraft port. Do not include CIDR values for any IP addresses or ranges that may fall into your own or any clients who may connect.

The `unblock` option simply just removes the firewall rule that filters out network traffic and resets `iptables` back to its previous state.

### [`port-forward.sh`](scripts/port-foward.sh)
```
Usage: port-forward.sh {up|down}
```
Sets up `iptables` rules for port forwarding.

Requires configuration before running. Check the script.

### [`setup.sh`](scripts/setup.sh)
```
Usage: setup.sh {up|down}
```
Automates the execution of the scripts above.

Requires configuration before running. Check the script.

### [`traffic-log.sh`](scripts/traffic-log.sh) (Optional)
```
Usage: traffic-log.sh <name>
```
Requires a string input for the name of the screen session. Runs a `tcpdump` process in a `screen` instance to capture only incoming network traffic from the internet on the Minecraft port and stores it into a `.pcap` file for later inspection.

Recommended to configure before running. Check the script.

## Limitations
- As mentioned previously, because traffic to the Minecraft server is masqueraded before it reaches the home server. The home server sees all Minecraft traffic as originating from the VPS through the Wireguard tunnel. I.e. on the server console logs, along with any other network monitoring tools running on the home server.