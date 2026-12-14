#!/bin/bash -ex

# Bind the floating IP (the address DNS resolves this host to) to the interface
# and make it the source of outgoing traffic, so peers (e.g. etcd, which checks
# the client cert against the source IP) see the advertised address.
# Persisted in NetworkManager so it survives reboots.
if [ -n "$FLOATING_IP_IF" ]; then
	floating_ip=$(host "$(hostname -s).$DPSRV_DOMAIN" | grep -oP '(?<=has address )\d+(\.\d+){3}' | head -1)

	if [ -n "$floating_ip" ]; then
		conn=$(nmcli -g GENERAL.CONNECTION device show $FLOATING_IP_IF)
		gw=$(ip -4 route show default dev $FLOATING_IP_IF | awk '{ print $3; exit }')

		if ! ip -4 addr show dev $FLOATING_IP_IF | grep -q "inet $floating_ip/"; then
			nmcli connection modify "$conn" +ipv4.addresses $floating_ip/32
			ip addr add $floating_ip/32 dev $FLOATING_IP_IF
		fi

		if [ -n "$gw" ] && ! ip -4 route show default | grep -q "src $floating_ip"; then
			nmcli connection modify "$conn" +ipv4.routes "0.0.0.0/0 $gw 50 src=$floating_ip onlink=true"
			ip route add default via $gw dev $FLOATING_IP_IF src $floating_ip metric 50 onlink
		fi
	fi
fi

crudini --set /etc/systemd/resolved.conf Resolve Domains "$DPSRV_DOMAIN"
systemctl restart systemd-resolved
