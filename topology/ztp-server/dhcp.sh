#!/bin/bash

install_packages() {
  apt update
  apt install -y dnsmasq iproute2 python3 python3-pip
  find $PWD -name 'requirements.txt'
  pip3 install -r /home/server/dhcp-server/requirements.txt
}

install_packages > /dev/null 2>&1

# set ip for DHCP server on eth1
ip addr add 192.168.100.1/24 dev eth1
ip link set eth1 up

cp /home/server/dnsmasq.conf /etc/dnsmasq.conf
dnsmasq --no-daemon &

cd /home/server
python3 dhcp-server &

sleep infinity
