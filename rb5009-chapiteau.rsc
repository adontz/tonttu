/user ssh-keys remove [find user=admin]
/tool netwatch remove [find]
/system scheduler remove [find name=wan-health-check]
/system script remove [find name=wan-health-check]
/system scheduler remove [find name=wan-dst-learn]
/system script remove [find name=wan-dst-learn]
/system script environment remove [find]
/system ntp client servers remove [find dynamic=no]
/ip route remove [find dynamic=no]
/ip firewall nat remove [find dynamic=no]
/ip firewall mangle remove [find dynamic=no]
/ip firewall filter remove [find dynamic=no]
/ip firewall raw remove [find dynamic=no]
/ip firewall address-list remove [find dynamic=no]
/ip dns static remove [find]
/ip dhcp-server network remove [find]
/ip dhcp-server remove [find]
/ip pool remove [find]
/ip dhcp-client remove [find dynamic=no]
/ip address remove [find dynamic=no]
/routing table remove [find name~"^WAN-"]
/interface list member remove [find dynamic=no]
/interface list remove [find name=MANAGEMENT]
/interface list remove [find name=WAN]
/interface list remove [find name=LAN]
/interface vlan remove [find]
/interface bridge vlan remove [find dynamic=no]
/interface bridge port remove [find dynamic=no]
/interface bridge remove [find]

/user ssh-keys add user=admin key="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMUGvW0fUY+GipV4AwKymxRiSGuvYQyaTJUbgLrYw8gO"

:for i from=1 to=10 do={
  :if ([:len [/interface find where name="ether1"]] = 0) do={ :delay 1s }
  :if ([:len [/interface find where name="ether2"]] = 0) do={ :delay 1s }
  :if ([:len [/interface find where name="ether3"]] = 0) do={ :delay 1s }
  :if ([:len [/interface find where name="ether4"]] = 0) do={ :delay 1s }
  :if ([:len [/interface find where name="ether8"]] = 0) do={ :delay 1s }
  :if ([:len [/interface find where name="sfp-sfpplus1"]] = 0) do={ :delay 1s }
}

:for i from=1 to=10 do={
  :if ([:len [/interface find where name="ether5"]] = 0) do={ :delay 1s }
  :if ([:len [/interface find where name="ether6"]] = 0) do={ :delay 1s }
  :if ([:len [/interface find where name="ether7"]] = 0) do={ :delay 1s }
}

/interface bridge

add name=brlan vlan-filtering=no frame-types=admit-only-vlan-tagged

/interface bridge port

add bridge=brlan interface=ether1 frame-types=admit-only-untagged-and-priority-tagged pvid=200
add bridge=brlan interface=ether2 frame-types=admit-only-untagged-and-priority-tagged pvid=210
add bridge=brlan interface=ether3 frame-types=admit-only-untagged-and-priority-tagged pvid=220
add bridge=brlan interface=ether4 frame-types=admit-only-untagged-and-priority-tagged pvid=230
add bridge=brlan interface=ether8 frame-types=admit-only-untagged-and-priority-tagged pvid=10
add bridge=brlan interface=sfp-sfpplus1 frame-types=admit-only-vlan-tagged

/interface bridge vlan

add bridge=brlan vlan-ids=10 tagged=brlan,sfp-sfpplus1 untagged=ether8
add bridge=brlan vlan-ids=200 tagged=brlan,sfp-sfpplus1 untagged=ether1
add bridge=brlan vlan-ids=210 tagged=brlan,sfp-sfpplus1 untagged=ether2
add bridge=brlan vlan-ids=220 tagged=brlan,sfp-sfpplus1 untagged=ether3
add bridge=brlan vlan-ids=230 tagged=brlan,sfp-sfpplus1 untagged=ether4

/interface vlan

add name=vlan10 interface=brlan vlan-id=10
add name=vlan200 interface=brlan vlan-id=200
add name=vlan210 interface=brlan vlan-id=210
add name=vlan220 interface=brlan vlan-id=220
add name=vlan230 interface=brlan vlan-id=230

/interface list
add name=WAN
add name=LAN
add name=MANAGEMENT

/interface list member

add interface=vlan10 list=MANAGEMENT comment="vlan10"

add interface=ether5 list=WAN comment="HERETNET"
add interface=ether6 list=WAN comment="STARLINK"
add interface=ether7 list=WAN comment="MAGTICOM"

add interface=vlan10 list=LAN comment="sfp-sfpplus1; ether8"
add interface=vlan200 list=LAN comment="sfp-sfpplus1; ether1"
add interface=vlan210 list=LAN comment="sfp-sfpplus1; ether2"
add interface=vlan220 list=LAN comment="sfp-sfpplus1; ether3"
add interface=vlan230 list=LAN comment="sfp-sfpplus1; ether4"

/routing table

add name=WAN-HERETNET fib
add name=WAN-STARLINK fib
add name=WAN-MAGTICOM fib

add name=WAN-HERETNET-DIRECT fib
add name=WAN-STARLINK-DIRECT fib
add name=WAN-MAGTICOM-DIRECT fib

/ip address

add address=172.22.10.1/24 interface=vlan10 comment="sfp-sfpplus1; ether8"
add address=172.22.200.1/24 interface=vlan200 comment="sfp-sfpplus1; ether1"
add address=172.22.210.1/24 interface=vlan210 comment="sfp-sfpplus1; ether2"
add address=172.22.220.1/24 interface=vlan220 comment="sfp-sfpplus1; ether3"
add address=172.22.230.1/24 interface=vlan230 comment="sfp-sfpplus1; ether4"

/ip dns

set allow-remote-requests=yes servers=1.1.1.3,1.0.0.3;

/ip dns static
add type=FWD name=windowsupdate.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_DST_STARLINK address-list-timeout=24h comment="WAN_DST_STARLINK"
add type=FWD name=update.microsoft.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_DST_STARLINK address-list-timeout=24h comment="WAN_DST_STARLINK"
add type=FWD name=delivery.mp.microsoft.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_DST_STARLINK address-list-timeout=24h comment="WAN_DST_STARLINK"
add type=FWD name=download.microsoft.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_DST_STARLINK address-list-timeout=24h comment="WAN_DST_STARLINK"
add type=FWD name=do.dsp.mp.microsoft.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_DST_STARLINK address-list-timeout=24h comment="WAN_DST_STARLINK"

/ip firewall address-list


add address=172.22.10.0/24 list=LAN
add address=172.22.200.0/24 list=LAN
add address=172.22.210.0/24 list=LAN
add address=172.22.220.0/24 list=LAN
add address=172.22.230.0/24 list=LAN


add list=UPLINK_BALANCED address=172.22.10.0/25
add list=UPLINK_LANDLINE address=172.22.10.128/26
add list=UPLINK_VSATDISH address=172.22.10.192/26
add list=UPLINK_LANDLINE address=172.22.200.0/24
add list=UPLINK_BALANCED address=172.22.210.0/25
add list=UPLINK_LANDLINE address=172.22.210.128/27
add list=UPLINK_VSATDISH address=172.22.210.160/27
add list=UPLINK_ISOLATED address=172.22.210.192/26
add list=UPLINK_BALANCED address=172.22.220.0/25
add list=UPLINK_LANDLINE address=172.22.220.128/27
add list=UPLINK_VSATDISH address=172.22.220.160/27
add list=UPLINK_ISOLATED address=172.22.220.192/26
add list=UPLINK_BALANCED address=172.22.230.0/25
add list=UPLINK_LANDLINE address=172.22.230.128/27
add list=UPLINK_VSATDISH address=172.22.230.160/27
add list=UPLINK_ISOLATED address=172.22.230.192/26

/ip firewall raw

add chain=prerouting action=accept    in-interface-list=LAN src-address=0.0.0.0 dst-address=255.255.255.255 protocol=udp src-port=68 dst-port=67 comment="ANTISPOOF: DHCP DISCOVER/REQUEST"
add chain=prerouting action=drop      in-interface=vlan10 src-address=!172.22.10.0/24 comment="ANTISPOOF: vlan10"
add chain=prerouting action=drop      in-interface=vlan200 src-address=!172.22.200.0/24 comment="ANTISPOOF: vlan200"
add chain=prerouting action=drop      in-interface=vlan210 src-address=!172.22.210.0/24 comment="ANTISPOOF: vlan210"
add chain=prerouting action=drop      in-interface=vlan220 src-address=!172.22.220.0/24 comment="ANTISPOOF: vlan220"
add chain=prerouting action=drop      in-interface=vlan230 src-address=!172.22.230.0/24 comment="ANTISPOOF: vlan230"

/ip firewall filter

add chain=input action=accept    connection-state=established,related,untracked
add chain=input action=drop      connection-state=invalid
add chain=input action=accept    protocol=icmp
add chain=input action=accept    dst-address=127.0.0.1
add chain=input action=accept    in-interface=vlan10
add chain=input action=accept    protocol=udp dst-port=53,67,123 in-interface-list=LAN
add chain=input action=accept    protocol=tcp dst-port=53 in-interface-list=LAN
add chain=input action=drop

add chain=forward action=accept  connection-state=established,related,untracked
add chain=forward action=drop    connection-state=new src-address-list=UPLINK_ISOLATED comment="UPLINK_ISOLATED"
add chain=forward action=drop    connection-state=invalid
add chain=forward action=accept  in-interface=vlan10
add chain=forward action=drop    connection-state=new in-interface-list=LAN out-interface-list=LAN
add chain=forward action=drop    connection-state=new connection-nat-state=!dstnat in-interface-list=WAN
add chain=forward action=accept  in-interface-list=LAN out-interface-list=WAN
add chain=forward action=accept  connection-nat-state=dstnat in-interface-list=WAN comment="port forwards (none yet)"
add chain=forward action=drop

/ip firewall mangle

add chain=prerouting action=mark-connection in-interface=ether5 src-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="WAN-HERETNET-DIRECT"
add chain=prerouting action=mark-connection in-interface=ether6 src-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="WAN-STARLINK-DIRECT"
add chain=prerouting action=mark-connection in-interface=ether7 src-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="WAN-MAGTICOM-DIRECT"

add chain=prerouting action=mark-connection in-interface-list=LAN dst-address=217.160.70.42/32 connection-state=new connection-mark=no-mark new-connection-mark="WAN-HERETNET-DIRECT" disabled=no
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address=213.202.211.221/32 connection-state=new connection-mark=no-mark new-connection-mark="WAN-STARLINK-DIRECT" disabled=no
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address=81.169.136.222/32 connection-state=new connection-mark=no-mark new-connection-mark="WAN-MAGTICOM-DIRECT" disabled=no

add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_BALANCED dst-address-list=WAN_DST_HERETNET connection-state=new connection-mark=no-mark new-connection-mark="WAN-HERETNET" disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_LANDLINE dst-address-list=WAN_DST_HERETNET connection-state=new connection-mark=no-mark new-connection-mark="WAN-HERETNET" disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_VSATDISH dst-address-list=WAN_DST_HERETNET connection-state=new connection-mark=no-mark new-connection-mark="WAN-HERETNET" disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"

add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_BALANCED dst-address-list=WAN_DST_HERETNET connection-state=new connection-mark=no-mark new-connection-mark="WAN-HERETNET" disabled=no comment="UPLINK-HERETNET-UP-STARLINK-dn"
add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_LANDLINE dst-address-list=WAN_DST_HERETNET connection-state=new connection-mark=no-mark new-connection-mark="WAN-HERETNET" disabled=no comment="UPLINK-HERETNET-UP-STARLINK-dn"
add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_VSATDISH dst-address-list=WAN_DST_HERETNET connection-state=new connection-mark=no-mark new-connection-mark="WAN-HERETNET" disabled=no comment="UPLINK-HERETNET-UP-STARLINK-dn"

add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_BALANCED dst-address-list=WAN_DST_STARLINK connection-state=new connection-mark=no-mark new-connection-mark="WAN-STARLINK" disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_LANDLINE dst-address-list=WAN_DST_STARLINK connection-state=new connection-mark=no-mark new-connection-mark="WAN-STARLINK" disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_VSATDISH dst-address-list=WAN_DST_STARLINK connection-state=new connection-mark=no-mark new-connection-mark="WAN-STARLINK" disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"

add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_BALANCED dst-address-list=WAN_DST_STARLINK connection-state=new connection-mark=no-mark new-connection-mark="WAN-STARLINK" disabled=yes comment="UPLINK-HERETNET-dn-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_LANDLINE dst-address-list=WAN_DST_STARLINK connection-state=new connection-mark=no-mark new-connection-mark="WAN-STARLINK" disabled=yes comment="UPLINK-HERETNET-dn-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_VSATDISH dst-address-list=WAN_DST_STARLINK connection-state=new connection-mark=no-mark new-connection-mark="WAN-STARLINK" disabled=yes comment="UPLINK-HERETNET-dn-STARLINK-UP"

add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_BALANCED dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="WAN-HERETNET" per-connection-classifier=both-addresses:2/0 disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_BALANCED dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="WAN-STARLINK" per-connection-classifier=both-addresses:2/1 disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"

add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_LANDLINE dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="WAN-HERETNET" disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_VSATDISH dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="WAN-STARLINK" disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"

add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_BALANCED dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="WAN-HERETNET" disabled=no comment="UPLINK-HERETNET-UP-STARLINK-dn"
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_LANDLINE dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="WAN-HERETNET" disabled=no comment="UPLINK-HERETNET-UP-STARLINK-dn"
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_VSATDISH dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="WAN-HERETNET" disabled=no comment="UPLINK-HERETNET-UP-STARLINK-dn"

add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_BALANCED dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="WAN-STARLINK" disabled=yes comment="UPLINK-HERETNET-dn-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_VSATDISH dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="WAN-STARLINK" disabled=yes comment="UPLINK-HERETNET-dn-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_LANDLINE dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="WAN-STARLINK" disabled=yes comment="UPLINK-HERETNET-dn-STARLINK-UP"

add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_BALANCED dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="WAN-MAGTICOM" disabled=yes comment="UPLINK-HERETNET-dn-STARLINK-dn"
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_LANDLINE dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="WAN-MAGTICOM" disabled=yes comment="UPLINK-HERETNET-dn-STARLINK-dn"
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_VSATDISH dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="WAN-MAGTICOM" disabled=yes comment="UPLINK-HERETNET-dn-STARLINK-dn"

add chain=prerouting action=mark-routing in-interface-list=LAN src-address-list=LAN dst-address-list=!LAN connection-mark="WAN-HERETNET" new-routing-mark="WAN-HERETNET"
add chain=prerouting action=mark-routing in-interface-list=LAN src-address-list=LAN dst-address-list=!LAN connection-mark="WAN-STARLINK" new-routing-mark="WAN-STARLINK"
add chain=prerouting action=mark-routing in-interface-list=LAN src-address-list=LAN dst-address-list=!LAN connection-mark="WAN-MAGTICOM" new-routing-mark="WAN-MAGTICOM"

add chain=prerouting action=mark-routing in-interface-list=LAN src-address-list=LAN dst-address-list=!LAN connection-mark="WAN-HERETNET-DIRECT" new-routing-mark="WAN-HERETNET-DIRECT"
add chain=prerouting action=mark-routing in-interface-list=LAN src-address-list=LAN dst-address-list=!LAN connection-mark="WAN-STARLINK-DIRECT" new-routing-mark="WAN-STARLINK-DIRECT"
add chain=prerouting action=mark-routing in-interface-list=LAN src-address-list=LAN dst-address-list=!LAN connection-mark="WAN-MAGTICOM-DIRECT" new-routing-mark="WAN-MAGTICOM-DIRECT"

add chain=output action=mark-routing dst-address-list=!LAN connection-mark="WAN-HERETNET-DIRECT" new-routing-mark="WAN-HERETNET-DIRECT"
add chain=output action=mark-routing dst-address-list=!LAN connection-mark="WAN-STARLINK-DIRECT" new-routing-mark="WAN-STARLINK-DIRECT"
add chain=output action=mark-routing dst-address-list=!LAN connection-mark="WAN-MAGTICOM-DIRECT" new-routing-mark="WAN-MAGTICOM-DIRECT"

/ip firewall nat

add chain=srcnat action=masquerade out-interface-list=WAN dst-address-list=!LAN

/ip neighbor discovery-settings

set discover-interface-list=MANAGEMENT

/ip route

add dst-address=217.160.70.42/32 gateway=ether5 comment="WAN-HERETNET-health-check"
add dst-address=217.160.70.42/32 blackhole distance=250 comment="BLACKHOLE-HERETNET-health-check"
add dst-address=213.202.211.221/32 gateway=ether6 comment="WAN-STARLINK-health-check"
add dst-address=213.202.211.221/32 blackhole distance=250 comment="BLACKHOLE-STARLINK-health-check"
add dst-address=81.169.136.222/32 gateway=ether7 comment="WAN-MAGTICOM-health-check"
add dst-address=81.169.136.222/32 blackhole distance=250 comment="BLACKHOLE-MAGTICOM-health-check"
add dst-address=0.0.0.0/0 gateway=ether5 distance=1 routing-table=main comment="WAN-HERETNET-main" disabled=no
add dst-address=0.0.0.0/0 gateway=ether6 distance=2 routing-table=main comment="WAN-STARLINK-main" disabled=yes
add dst-address=0.0.0.0/0 gateway=ether7 distance=3 routing-table=main comment="WAN-MAGTICOM-main" disabled=yes

add dst-address=0.0.0.0/0 gateway=ether5 distance=1 routing-table=WAN-HERETNET comment="WAN-HERETNET-uplink" disabled=no
add dst-address=0.0.0.0/0 gateway=ether6 distance=2 routing-table=WAN-HERETNET comment="WAN-STARLINK-uplink" disabled=yes
add dst-address=0.0.0.0/0 blackhole distance=250 routing-table=WAN-HERETNET comment="BLACKHOLE-HERETNET-uplink"

add dst-address=0.0.0.0/0 gateway=ether6 distance=1 routing-table=WAN-STARLINK comment="WAN-STARLINK-uplink" disabled=yes
add dst-address=0.0.0.0/0 gateway=ether5 distance=2 routing-table=WAN-STARLINK comment="WAN-HERETNET-uplink" disabled=no
add dst-address=0.0.0.0/0 blackhole distance=250 routing-table=WAN-STARLINK comment="BLACKHOLE-STARLINK-uplink"

add dst-address=0.0.0.0/0 gateway=ether7 distance=1 routing-table=WAN-MAGTICOM comment="WAN-MAGTICOM-uplink" disabled=yes
add dst-address=0.0.0.0/0 blackhole distance=250 routing-table=WAN-MAGTICOM comment="BLACKHOLE-MAGTICOM-uplink"

add dst-address=0.0.0.0/0 gateway=ether5 distance=1 routing-table=WAN-HERETNET-DIRECT comment="WAN-HERETNET-direct"
add dst-address=0.0.0.0/0 blackhole distance=250 routing-table=WAN-HERETNET-DIRECT comment="BLACKHOLE-HERETNET-direct"
add dst-address=0.0.0.0/0 gateway=ether6 distance=1 routing-table=WAN-STARLINK-DIRECT comment="WAN-STARLINK-direct"
add dst-address=0.0.0.0/0 blackhole distance=250 routing-table=WAN-STARLINK-DIRECT comment="BLACKHOLE-STARLINK-direct"
add dst-address=0.0.0.0/0 gateway=ether7 distance=1 routing-table=WAN-MAGTICOM-DIRECT comment="WAN-MAGTICOM-direct"
add dst-address=0.0.0.0/0 blackhole distance=250 routing-table=WAN-MAGTICOM-DIRECT comment="BLACKHOLE-MAGTICOM-direct"

/ip settings

set rp-filter=no

/ipv6 settings

set disable-ipv6=yes forward=no accept-router-advertisements=no

/ip dhcp-client

add interface=ether5 add-default-route=no use-peer-dns=no use-peer-ntp=no comment="ether5" script="\n\
:if (\$bound=1) do={\n\
  /ip route set [find where comment~\"^WAN-HERETNET\"] gateway=(\$\"gateway-address\" . \"%ether5\")\n\
}\n\
"

add interface=ether6 add-default-route=no use-peer-dns=no use-peer-ntp=no comment="ether6" script="\n\
:if (\$bound=1) do={\n\
  /ip route set [find where comment~\"^WAN-STARLINK\"] gateway=(\$\"gateway-address\" . \"%ether6\")\n\
}\n\
"

add interface=ether7 add-default-route=no use-peer-dns=no use-peer-ntp=no comment="ether7" script="\n\
:if (\$bound=1) do={\n\
  /ip route set [find where comment~\"^WAN-MAGTICOM\"] gateway=(\$\"gateway-address\" . \"%ether7\")\n\
}\n\
"

/ip pool

add name="vlan10-pool" ranges="172.22.10.32/27,172.22.10.64/27,172.22.10.96/27";
add name="vlan200-pool" ranges="172.22.200.32/27,172.22.200.64/27,172.22.200.96/27";
add name="vlan210-pool" ranges="172.22.210.32/27,172.22.210.64/27,172.22.210.96/27";
add name="vlan220-pool" ranges="172.22.220.32/27,172.22.220.64/27,172.22.220.96/27";
add name="vlan230-pool" ranges="172.22.230.32/27,172.22.230.64/27,172.22.230.96/27";

/ip dhcp-server

add name="vlan10-server" interface=vlan10 address-pool="vlan10-pool" lease-time=1440m disabled=no comment="VLAN10";
add name="vlan200-server" interface=vlan200 address-pool="vlan200-pool" lease-time=30m disabled=no comment="VLAN200";
add name="vlan210-server" interface=vlan210 address-pool="vlan210-pool" lease-time=4320m disabled=no comment="VLAN210";
add name="vlan220-server" interface=vlan220 address-pool="vlan220-pool" lease-time=4320m disabled=no comment="VLAN220";
add name="vlan230-server" interface=vlan230 address-pool="vlan230-pool" lease-time=4320m disabled=no comment="VLAN230";

/ip dhcp-server network

add address="172.22.10.0/24" gateway=172.22.10.1 dns-server=172.22.10.1 ntp-server=172.22.10.1 comment="VLAN10";
add address="172.22.200.0/24" gateway=172.22.200.1 dns-server=172.22.200.1 ntp-server=172.22.200.1 comment="VLAN200";
add address="172.22.210.0/24" gateway=172.22.210.1 dns-server=172.22.210.1 ntp-server=172.22.210.1 comment="VLAN210";
add address="172.22.220.0/24" gateway=172.22.220.1 dns-server=172.22.220.1 ntp-server=172.22.220.1 comment="VLAN220";
add address="172.22.230.0/24" gateway=172.22.230.1 dns-server=172.22.230.1 ntp-server=172.22.230.1 comment="VLAN230";

/ip service

set telnet disabled=yes
set ftp disabled=yes

/tool mac-server

set allowed-interface-list=MANAGEMENT

/tool mac-server mac-winbox

set allowed-interface-list=MANAGEMENT

/tool netwatch

add type=icmp interval=5s packet-count=3 packet-interval=100ms thr-avg=1s packet-size=64 startup-delay=15s timeout=1s comment="HERETNET_health_check" host=217.160.70.42
add type=icmp interval=5s packet-count=3 packet-interval=100ms thr-avg=1s packet-size=64 startup-delay=15s timeout=1s comment="STARLINK_health_check" host=213.202.211.221
add type=icmp interval=5s packet-count=3 packet-interval=100ms thr-avg=1s packet-size=64 startup-delay=15s timeout=1s comment="MAGTICOM_health_check" host=81.169.136.222

/system clock

set time-zone-autodetect=no time-zone-name=Asia/Tbilisi

/system ntp client

set enabled=yes

/system ntp server

set enabled=yes

/system ntp client servers

add address=0.tr.pool.ntp.org
add address=1.tr.pool.ntp.org
add address=2.tr.pool.ntp.org
add address=3.tr.pool.ntp.org
add address=0.bg.pool.ntp.org
add address=1.bg.pool.ntp.org
add address=2.bg.pool.ntp.org
add address=3.bg.pool.ntp.org

/system script

add name=wan-health-check policy=read,write,test source="\n\
    :global wanStatusOld\n\
    :global wanStatusNewCounter\n\
\n\
    :if ([:typeof \$wanStatusOld] = \"nothing\") do={\n\
      :set wanStatusOld \"UNDEFINED\"\n\
      :set wanStatusNewCounter 0\n\
    }\n\
\n\
    :local HERETNET_status [/tool netwatch get [find where comment=(\"HERETNET_health_check\")] status]\n\
    :local STARLINK_status [/tool netwatch get [find where comment=(\"STARLINK_health_check\")] status]\n\
    :local wanStatusNew (\"HERETNET-\" . \$HERETNET_status . \"-STARLINK-\" . \$STARLINK_status)\n\
    :local wanStatusIsDefined ((\$HERETNET_status != \"unknown\") && (\$STARLINK_status != \"unknown\"))\n\
\n\
    :if (\$wanStatusIsDefined && (\$wanStatusNew != \$wanStatusOld)) do={\n\
      :set wanStatusNewCounter (\$wanStatusNewCounter + 1)\n\
\n\
      :if (\$wanStatusNewCounter >= 3) do={\n\
        :if (\$HERETNET_status = \"up\") do={\n\
          :if (\$STARLINK_status = \"up\") do={\n\
            # HERETNET-UP-STARLINK-UP\n\
            /ip route set [find where comment~\"^WAN-HERETNET-(main|uplink)\"] disabled=no\n\
            /ip route set [find where comment~\"^WAN-STARLINK-(main|uplink)\"] disabled=no\n\
            /ip route set [find where comment~\"^WAN-MAGTICOM-(main|uplink)\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-UP-STARLINK-UP\"] disabled=no\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-UP-STARLINK-dn\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-dn-STARLINK-UP\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-dn-STARLINK-dn\"] disabled=yes\n\
            /ip firewall connection remove [find where connection-mark=\"WAN-MAGTICOM\"]\n\
\n\
            :local MAGTICOM_address [:tostr [/ip dhcp-client get [find where interface=ether7] address]]\n\
\n\
            :if ([:len \$MAGTICOM_address] > 0) do={\n\
              :set MAGTICOM_address [:pick \$MAGTICOM_address 0 [:find \$MAGTICOM_address \"/\"]]\n\
              /ip firewall connection remove [find where reply-dst-address~(\"^\" . \$MAGTICOM_address . \":\")]\n\
            }\n\
          } else={\n\
            # HERETNET-UP-STARLINK-dn\n\
            /ip route set [find where comment~\"^WAN-HERETNET-(main|uplink)\"] disabled=no\n\
            /ip route set [find where comment~\"^WAN-STARLINK-(main|uplink)\"] disabled=yes\n\
            /ip route set [find where comment~\"^WAN-MAGTICOM-(main|uplink)\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-UP-STARLINK-UP\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-UP-STARLINK-dn\"] disabled=no\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-dn-STARLINK-UP\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-dn-STARLINK-dn\"] disabled=yes\n\
            /ip firewall connection remove [find where connection-mark=\"WAN-STARLINK\"]\n\
            /ip firewall connection remove [find where connection-mark=\"WAN-MAGTICOM\"]\n\
\n\
            :local STARLINK_address [:tostr [/ip dhcp-client get [find where interface=ether6] address]]\n\
\n\
            :if ([:len \$STARLINK_address] > 0) do={\n\
              :set STARLINK_address [:pick \$STARLINK_address 0 [:find \$STARLINK_address \"/\"]]\n\
              /ip firewall connection remove [find where reply-dst-address~(\"^\" . \$STARLINK_address . \":\")]\n\
            }\n\
\n\
            :local MAGTICOM_address [:tostr [/ip dhcp-client get [find where interface=ether7] address]]\n\
\n\
            :if ([:len \$MAGTICOM_address] > 0) do={\n\
              :set MAGTICOM_address [:pick \$MAGTICOM_address 0 [:find \$MAGTICOM_address \"/\"]]\n\
              /ip firewall connection remove [find where reply-dst-address~(\"^\" . \$MAGTICOM_address . \":\")]\n\
            }\n\
          }\n\
        } else={\n\
          :if (\$STARLINK_status = \"up\") do={\n\
            # HERETNET-dn-STARLINK-UP\n\
            /ip route set [find where comment~\"^WAN-HERETNET-(main|uplink)\"] disabled=yes\n\
            /ip route set [find where comment~\"^WAN-STARLINK-(main|uplink)\"] disabled=no\n\
            /ip route set [find where comment~\"^WAN-MAGTICOM-(main|uplink)\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-UP-STARLINK-UP\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-UP-STARLINK-dn\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-dn-STARLINK-UP\"] disabled=no\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-dn-STARLINK-dn\"] disabled=yes\n\
            /ip firewall connection remove [find where connection-mark=\"WAN-HERETNET\"]\n\
            /ip firewall connection remove [find where connection-mark=\"WAN-MAGTICOM\"]\n\
\n\
            :local HERETNET_address [:tostr [/ip dhcp-client get [find where interface=ether5] address]]\n\
\n\
            :if ([:len \$HERETNET_address] > 0) do={\n\
              :set HERETNET_address [:pick \$HERETNET_address 0 [:find \$HERETNET_address \"/\"]]\n\
              /ip firewall connection remove [find where reply-dst-address~(\"^\" . \$HERETNET_address . \":\")]\n\
            }\n\
\n\
            :local MAGTICOM_address [:tostr [/ip dhcp-client get [find where interface=ether7] address]]\n\
\n\
            :if ([:len \$MAGTICOM_address] > 0) do={\n\
              :set MAGTICOM_address [:pick \$MAGTICOM_address 0 [:find \$MAGTICOM_address \"/\"]]\n\
              /ip firewall connection remove [find where reply-dst-address~(\"^\" . \$MAGTICOM_address . \":\")]\n\
            }\n\
          } else={\n\
            # HERETNET-dn-STARLINK-dn\n\
            /ip route set [find where comment~\"^WAN-HERETNET-(main|uplink)\"] disabled=yes\n\
            /ip route set [find where comment~\"^WAN-STARLINK-(main|uplink)\"] disabled=yes\n\
            /ip route set [find where comment~\"^WAN-MAGTICOM-(main|uplink)\"] disabled=no\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-UP-STARLINK-UP\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-UP-STARLINK-dn\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-dn-STARLINK-UP\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-dn-STARLINK-dn\"] disabled=no\n\
            /ip firewall connection remove [find where connection-mark=\"WAN-HERETNET\"]\n\
            /ip firewall connection remove [find where connection-mark=\"WAN-STARLINK\"]\n\
\n\
            :local HERETNET_address [:tostr [/ip dhcp-client get [find where interface=ether5] address]]\n\
\n\
            :if ([:len \$HERETNET_address] > 0) do={\n\
              :set HERETNET_address [:pick \$HERETNET_address 0 [:find \$HERETNET_address \"/\"]]\n\
              /ip firewall connection remove [find where reply-dst-address~(\"^\" . \$HERETNET_address . \":\")]\n\
            }\n\
\n\
            :local STARLINK_address [:tostr [/ip dhcp-client get [find where interface=ether6] address]]\n\
\n\
            :if ([:len \$STARLINK_address] > 0) do={\n\
              :set STARLINK_address [:pick \$STARLINK_address 0 [:find \$STARLINK_address \"/\"]]\n\
              /ip firewall connection remove [find where reply-dst-address~(\"^\" . \$STARLINK_address . \":\")]\n\
            }\n\
          }\n\
        }\n\
\n\
        :set wanStatusOld \$wanStatusNew\n\
        :set wanStatusNewCounter 0\n\
      }\n\
    } else={\n\
      :set wanStatusNewCounter 0\n\
    }\n\
    \n\
"

add name=wan-dst-learn policy=read,write source="\n\
    # Every 15 minutes: sum LAN<->internet traffic per destination /24 over the last 24h (hourly buckets).\n\
    # Download (reply bytes) >= 100 MiB and >= 50 x upload (original bytes) -> add the /24 to WAN_DST_STARLINK for 30 days.\n\
    :global wdRunning\n\
    :global wdRun\n\
    :global wdConns\n\
    :global wdTraffic\n\
\n\
    :if (\$wdRunning = true) do={\n\
      :log warning \"wan-dst-learn: previous run still active, skipping\"\n\
    } else={\n\
      :set wdRunning true\n\
      :do {\n\
        :local windowSlots 24\n\
        :local runsPerSlot 4\n\
        :local minDownload 104857600\n\
        :local minRatio 50\n\
        :local listName \"WAN_DST_STARLINK\"\n\
        :local listTimeout 30d\n\
\n\
        :if ([:typeof \$wdRun] != \"num\") do={ :set wdRun 0 }\n\
        :if ([:typeof \$wdConns] != \"array\") do={ :set wdConns ({}) }\n\
        :if ([:typeof \$wdTraffic] != \"array\") do={ :set wdTraffic ({}) }\n\
        :set wdRun (\$wdRun + 1)\n\
        :local slot (\$wdRun / \$runsPerSlot)\n\
        :local slotKey [:tostr \$slot]\n\
\n\
        # LAN-originated internet connections carry exactly one of these marks; ISOLATED, LAN-to-LAN,\n\
        # router-local, health-check (-DIRECT) and inbound connections do not.\n\
        :local seen ({})\n\
        :foreach c in=[/ip firewall connection find where (connection-mark=\"WAN-HERETNET\" or connection-mark=\"WAN-STARLINK\" or connection-mark=\"WAN-MAGTICOM\")] do={\n\
          :do {\n\
            :local cd [/ip firewall connection get \$c]\n\
            :local id [:tostr \$c]\n\
            :local up (\$cd->\"orig-bytes\")\n\
            :local down (\$cd->\"repl-bytes\")\n\
            :local dUp \$up\n\
            :local dDown \$down\n\
            :local prev (\$wdConns->\$id)\n\
            :if ([:typeof \$prev] = \"array\") do={\n\
              :if ((\$up >= (\$prev->0)) && (\$down >= (\$prev->1))) do={\n\
                :set dUp (\$up - (\$prev->0))\n\
                :set dDown (\$down - (\$prev->1))\n\
              }\n\
            }\n\
            :set (\$seen->\$id) {\$up; \$down}\n\
\n\
            :if ((\$dUp + \$dDown) > 0) do={\n\
              :local dst (\$cd->\"dst-address\")\n\
              :local portPos [:find \$dst \":\"]\n\
              :if ([:typeof \$portPos] = \"num\") do={ :set dst [:pick \$dst 0 \$portPos] }\n\
              :local net ([:tostr ([:toip \$dst] & 255.255.255.0)] . \"/24\")\n\
              :local buckets (\$wdTraffic->\$net)\n\
              :if ([:typeof \$buckets] != \"array\") do={ :set buckets ({}) }\n\
              :local bucket (\$buckets->\$slotKey)\n\
              :local bUp \$dUp\n\
              :local bDown \$dDown\n\
              :if ([:typeof \$bucket] = \"array\") do={\n\
                :set bUp ((\$bucket->0) + \$dUp)\n\
                :set bDown ((\$bucket->1) + \$dDown)\n\
              }\n\
              :set (\$buckets->\$slotKey) {\$bUp; \$bDown}\n\
              :set (\$wdTraffic->\$net) \$buckets\n\
            }\n\
          } on-error={}\n\
        }\n\
        :set wdConns \$seen\n\
\n\
        :local minSlot (\$slot - \$windowSlots)\n\
        :local kept ({})\n\
        :foreach net,buckets in=\$wdTraffic do={\n\
          :local keptBuckets ({})\n\
          :local totalUp 0\n\
          :local totalDown 0\n\
          :foreach key,bucket in=\$buckets do={\n\
            :if ([:tonum \$key] >= \$minSlot) do={\n\
              :set (\$keptBuckets->\$key) \$bucket\n\
              :set totalUp (\$totalUp + (\$bucket->0))\n\
              :set totalDown (\$totalDown + (\$bucket->1))\n\
            }\n\
          }\n\
          :if ([:len \$keptBuckets] > 0) do={\n\
            :set (\$kept->\$net) \$keptBuckets\n\
            :if ((\$totalDown >= \$minDownload) && (\$totalDown >= (\$totalUp * \$minRatio))) do={\n\
              :if ([:len [/ip firewall address-list find where list=\$listName and address=\$net]] = 0) do={\n\
                :do {\n\
                  /ip firewall address-list add list=\$listName address=\$net timeout=\$listTimeout comment=\"wan-dst-learn\"\n\
                  :log info (\"wan-dst-learn: added \" . \$net . \" to \" . \$listName . \" for 30d: down \" . (\$totalDown / 1048576) . \" MiB, up \" . (\$totalUp / 1048576) . \" MiB in last 24h\")\n\
                } on-error={\n\
                  :log warning (\"wan-dst-learn: failed to add \" . \$net . \" to \" . \$listName)\n\
                }\n\
              }\n\
            }\n\
          }\n\
        }\n\
        :set wdTraffic \$kept\n\
      } on-error={\n\
        :log error \"wan-dst-learn: run failed\"\n\
      }\n\
      :set wdRunning false\n\
    }\n\
    \n\
"

/system scheduler

add name=wan-health-check interval=5s on-event="/system script run wan-health-check" policy=read,write,test
add name=wan-dst-learn interval=15m on-event="/system script run wan-dst-learn" policy=read,write

/interface bridge set brlan vlan-filtering=yes
