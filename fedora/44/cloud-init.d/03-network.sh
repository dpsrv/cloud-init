#!/bin/bash -ex

# Bind the floating IP (the address DNS resolves this host to) to the interface.
# Persisted in NetworkManager so it survives reboots; k3s advertises this IP.
if [ -n "$FLOATING_IP_IF" ]; then
	floating_ip=$(host "$(hostname -s).$DPSRV_DOMAIN" | grep -oP '(?<=has address )\d+(\.\d+){3}' | head -1)

	if [ -n "$floating_ip" ] && ! ip -4 addr show dev $FLOATING_IP_IF | grep -q "inet $floating_ip/"; then
		conn=$(nmcli -g GENERAL.CONNECTION device show $FLOATING_IP_IF)
		nmcli connection modify "$conn" +ipv4.addresses $floating_ip/32
		ip addr add $floating_ip/32 dev $FLOATING_IP_IF
	fi
fi

crudini --set /etc/systemd/resolved.conf Resolve Domains "$DPSRV_DOMAIN"
systemctl restart systemd-resolved
