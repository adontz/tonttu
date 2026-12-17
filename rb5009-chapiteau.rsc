/user ssh-keys add user=admin key="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMUGvW0fUY+GipV4AwKymxRiSGuvYQyaTJUbgLrYw8gO"

/interface list
add name=WAN
add name=LAN

/interface list member
add interface=ether1 list=LAN comment=ACCESS_200
add interface=ether2 list=LAN comment=ACCESS_210
add interface=ether3 list=LAN comment=ACCESS_220
add interface=ether4 list=LAN comment=ACCESS_230
add interface=ether8 list=LAN comment=ACCESS_10
add interface=sfp1-sfpplus1 list=LAN comment=ACCESS_TRUNK
add interface=ether5 list=WAN comment=HERETNET
add interface=ether6 list=WAN comment=STARLINK
add interface=ether7 list=WAN comment=MAGTICOM

/ip address
add address=172.22.200.1/24 interface=ether1 comment=ACCESS_200
add address=172.22.210.1/24 interface=ether2 comment=ACCESS_210
add address=172.22.220.1/24 interface=ether3 comment=ACCESS_220
add address=172.22.230.1/24 interface=ether4 comment=ACCESS_230
add address=172.22.10.1/24 interface=ether8 comment=ACCESS_10
add address=172.22.10.1/24 interface=sfp1-sfpplus1 comment=ACCESS_TRUNK
add address=172.22.200.1/24 interface=sfp1-sfpplus1 comment=ACCESS_TRUNK
add address=172.22.210.1/24 interface=sfp1-sfpplus1 comment=ACCESS_TRUNK
add address=172.22.220.1/24 interface=sfp1-sfpplus1 comment=ACCESS_TRUNK
add address=172.22.230.1/24 interface=sfp1-sfpplus1 comment=ACCESS_TRUNK

/ip firewall address-list
add list=UPLINK_BOTH address=172.22.10.0/25
add list=UPLINK_WAN1 address=172.22.10.128/27
add list=UPLINK_WAN2 address=172.22.10.160/27
add list=UPLINK_NONE address=172.22.10.192/27
add list=UPLINK_BOTH address=172.22.200.0/25
add list=UPLINK_WAN1 address=172.22.200.128/27
add list=UPLINK_WAN2 address=172.22.200.160/27
add list=UPLINK_NONE address=172.22.200.192/27
add list=UPLINK_BOTH address=172.22.210.0/25
add list=UPLINK_WAN1 address=172.22.210.128/27
add list=UPLINK_WAN2 address=172.22.210.160/27
add list=UPLINK_NONE address=172.22.210.192/27
add list=UPLINK_BOTH address=172.22.220.0/25
add list=UPLINK_WAN1 address=172.22.220.128/27
add list=UPLINK_WAN2 address=172.22.220.160/27
add list=UPLINK_NONE address=172.22.220.192/27
add list=UPLINK_BOTH address=172.22.230.0/25
add list=UPLINK_WAN1 address=172.22.230.128/27
add list=UPLINK_WAN2 address=172.22.230.160/27
add list=UPLINK_NONE address=172.22.230.192/27

/ip settings
set rp-filter=no

/routing table
add name=only_HERETNET fib
add name=only_STARLINK fib

/ip route
add dst-address=217.160.70.42/32 gateway=ether5 comment=HERETNET_health_check_default
add dst-address=217.160.70.42/32 blackhole distance=250 comment=HERETNET_health_check_blackhole
add dst-address=213.202.211.221/32 gateway=ether6 comment=STARLINK_health_check_default
add dst-address=213.202.211.221/32 blackhole distance=250 comment=STARLINK_health_check_blackhole
add dst-address=81.169.136.222/32 gateway=ether7 comment=MAGTICOM_health_check_default
add dst-address=81.169.136.222/32 blackhole distance=250 comment=MAGTICOM_health_check_blackhole

add dst-address=0.0.0.0/0 gateway=ether5 distance=1 comment=HERETNET_default disabled=yes
add dst-address=0.0.0.0/0 gateway=ether6 distance=1 comment=STARLINK_default disabled=yes
add dst-address=0.0.0.0/0 gateway=ether7 distance=1 comment=MAGTICOM_default disabled=yes

/ip dhcp-client
add interface=ether5 add-default-route=no use-peer-dns=no use-peer-ntp=no comment=ether5 script=":if (\$bound=1) do={\n\
  /ip route set [find where comment~\"^HERETNET_\"] gateway=(\$\"gateway-address%ether5\")\n\
}\n\
"
add interface=ether6 add-default-route=no use-peer-dns=no use-peer-ntp=no comment=ether6 script=":if (\$bound=1) do={\n\
  /ip route set [find where comment~\"^STARLINK_\"] gateway=(\$\"gateway-address%ether6\")\n\
}\n\
"
add interface=ether7 add-default-route=no use-peer-dns=no use-peer-ntp=no comment=ether7 script=":if (\$bound=1) do={\n\
  /ip route set [find where comment~\"^MAGTICOM_\"] gateway=(\$\"gateway-address%ether7\")\n\
}\n\
"

/tool netwatch

add type=icmp host=217.160.70.42 interval=15s packet-count=5 packet-interval=100ms packet-size=64 startup-delay=15s timeout=5s ttl=1 comment=HERETNET_health_check test-script="" down-script="" up-script="" 
add type=icmp host=213.202.211.221 interval=15s packet-count=5 packet-interval=100ms packet-size=64 startup-delay=15s timeout=5s ttl=1 comment=STARLINK_health_check test-script="" down-script="" up-script="" 
add type=icmp host=81.169.136.222 interval=15s packet-count=5 packet-interval=100ms packet-size=64 startup-delay=15s timeout=5s ttl=1 comment=MAGTICOM_health_check test-script="" down-script="" up-script="" 
