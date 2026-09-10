#!/bin/bash -ex

dnf install -y \
	dnf-plugins-core \
	net-tools \
	bind-utils \
	nfs-utils \
	nc \
	bzip2 \
	tcpdump \
	tmux \
	colorized-logs \
	openssl \
	jq \
	cronie \
	crudini \
	htop \
	nload \
	yq \
	unzip \
	swaks \
	testssl \
	httpd-tools \
	sysbench

systemctl enable --now crond
