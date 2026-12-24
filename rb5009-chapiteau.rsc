# /system reset-configuration keep-users=yes no-defaults=yes run-after-reset=rb5009-chapiteau.rsc skip-backup=yes

/system identity set name="gw-asya"

/user ssh-keys remove [find user=admin]
/user ssh-keys add user=admin key="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMUGvW0fUY+GipV4AwKymxRiSGuvYQyaTJUbgLrYw8gO"
/user ssh-keys add user=admin key="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILAYZ7KoJnoNo8s9BgTzvFoUXFbxbFjZmqhOGdKgfdjQ"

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

/interface ethernet

set sfp-sfpplus1 auto-negotiation=yes advertise=1G-baseT-half,1G-baseT-full,1G-baseX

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

add name=RM-HERETNET fib
add name=RM-STARLINK fib
add name=RM-MAGTICOM fib

add name=RM-HERETNET-DIRECT fib
add name=RM-STARLINK-DIRECT fib
add name=RM-MAGTICOM-DIRECT fib

/ip address

add address=172.22.10.1/24 interface=vlan10 comment="sfp-sfpplus1; ether8"
add address=172.22.200.1/24 interface=vlan200 comment="sfp-sfpplus1; ether1"
add address=172.22.210.1/24 interface=vlan210 comment="sfp-sfpplus1; ether2"
add address=172.22.220.1/24 interface=vlan220 comment="sfp-sfpplus1; ether3"
add address=172.22.230.1/24 interface=vlan230 comment="sfp-sfpplus1; ether4"

/ip dns

set allow-remote-requests=yes servers=1.1.1.3,1.0.0.3;

/ip dns static

add type=FWD name=1a-1791.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=adjaranet.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=aiv-cdn.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=aiv-delivery.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=almalinux.org match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=amazonvideo.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=android.clients.google.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=api.snapcraft.io match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=appldnld.apple.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=archive.mozilla.org match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=archive.ubuntu.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=assets1.xboxlive.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=assets2.xboxlive.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=bamgrid.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=bilibili.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=bilivideo.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=cbsaavideo.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=cbsivideo.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=cdn.redhat.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=cdninstagram.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=centos.org match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=crunchyroll.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=d4c.nintendo.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=dailymotion.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=dazn.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=deb.debian.org match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=delivery.mp.microsoft.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=disney-plus.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=disneyplus.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=disneystreaming.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=dl.google.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=dl.l.google.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=dl.playstation.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=dlassets.xboxlive.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=dmcdn.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=do.dsp.mp.microsoft.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=download-installer.cdn.mozilla.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=download.epicgames.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=download.microsoft.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=download.mozilla.org match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=dssott.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=emdl.ws.microsoft.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=epicgames-download1.akamaized.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=fastly-download.epicgames.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=fbcdn.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=fbsbx.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=fedoraproject.org match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=flathub.org match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=gdmf.apple.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=googlevideo.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=gvt1.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=hbomax.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=hbomaxcdn.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=hulu.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=huluim.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=hulustream.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=iosapps.itunes.apple.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=iq.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=iqiyi.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=ivi.ru match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=jtvnw.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=kick.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=kinopoisk.ru match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=kion.ru match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=max.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=mesu.apple.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=miui.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=more.tv match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=mubi.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=myvideo.ge match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=netflix.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=netflix.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=nflxext.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=nflximg.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=nflximg.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=nflxso.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=nflxvideo.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=officecdn.microsoft.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=okko.tv match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=oscdn.apple.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=ospserver.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=osrecovery.apple.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=osxapps.itunes.apple.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=ota.googlezip.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=paramountplus.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=peacocktv.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=play.googleapis.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=plex.tv match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=pluto.tv match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=ports.ubuntu.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=premier.one match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=primevideo.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=pv-cdn.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=rockylinux.org match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=rumble.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=rutube.ru match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=security.debian.org match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=security.ubuntu.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=snapcraftcontent.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=start.ru match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=steamcontent.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=steampipe.akamaized.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=swcdn.apple.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=swdist.apple.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=swdownload.apple.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=swscan.apple.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=tiktok.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=tiktokcdn-us.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=tiktokcdn.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=tiktokv.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=ttvnw.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=tubi.tv match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=tubitv.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=tv.apple.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=twimg.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=twitch.tv match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=twitchcdn.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=twitchsvc.net match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=update.googleapis.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=update.microsoft.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=updates-http.cdn-apple.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=updates.cdn-apple.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=vimeo.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=vimeocdn.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=vkvideo.ru match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=windowsupdate.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=windowsupdate.microsoft.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=wink.ru match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=youku.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=youtu.be match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=youtube-nocookie.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=youtube.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=youtubei.googleapis.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"
add type=FWD name=ytimg.com match-subdomain=yes forward-to=1.1.1.3 address-list=WAN_FORCED_STARLINK comment="WAN_FORCED_STARLINK"

/ip firewall address-list

add address=240.0.0.0/4 list=SPECIAL
add address=0.0.0.0/8 list=SPECIAL
add address=10.0.0.0/8 list=SPECIAL
add address=127.0.0.0/8 list=SPECIAL
add address=100.64.0.0/10 list=SPECIAL
add address=172.16.0.0/12 list=SPECIAL
add address=169.254.0.0/16 list=SPECIAL
add address=192.168.0.0/16 list=SPECIAL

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
add chain=forward action=drop    connection-state=new in-interface-list=LAN out-interface-list=WAN dst-address-list=SPECIAL
add chain=forward action=drop    connection-state=new in-interface-list=LAN out-interface-list=LAN
add chain=forward action=drop    connection-state=new connection-nat-state=!dstnat in-interface-list=WAN
add chain=forward action=accept  in-interface-list=LAN out-interface-list=WAN
add chain=forward action=accept  connection-nat-state=dstnat in-interface-list=WAN comment="port forwards (none yet)"
add chain=forward action=drop

/ip firewall mangle

add chain=prerouting action=mark-connection in-interface=ether5 src-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="CM-HERETNET-DIRECT"
add chain=prerouting action=mark-connection in-interface=ether6 src-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="CM-STARLINK-DIRECT"
add chain=prerouting action=mark-connection in-interface=ether7 src-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="CM-MAGTICOM-DIRECT"

add chain=prerouting action=mark-connection in-interface-list=LAN dst-address=51.158.1.21/32 connection-state=new connection-mark=no-mark new-connection-mark="CM-HERETNET-DIRECT" disabled=no
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address=108.61.210.117/32 connection-state=new connection-mark=no-mark new-connection-mark="CM-STARLINK-DIRECT" disabled=no
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address=141.95.207.211/32 connection-state=new connection-mark=no-mark new-connection-mark="CM-MAGTICOM-DIRECT" disabled=no
add chain=prerouting action=mark-connection in-interface=vlan10 dst-address=192.168.100.1/32 connection-state=new connection-mark=no-mark new-connection-mark="CM-STARLINK-DIRECT" comment="STATIC-RT-STARLINK"

add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_BALANCED dst-address-list=WAN_FORCED_HERETNET connection-state=new connection-mark=no-mark new-connection-mark="CM-HERETNET" disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_LANDLINE dst-address-list=WAN_FORCED_HERETNET connection-state=new connection-mark=no-mark new-connection-mark="CM-HERETNET" disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_VSATDISH dst-address-list=WAN_FORCED_HERETNET connection-state=new connection-mark=no-mark new-connection-mark="CM-HERETNET" disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"

add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_BALANCED dst-address-list=WAN_FORCED_HERETNET connection-state=new connection-mark=no-mark new-connection-mark="CM-HERETNET" disabled=no comment="UPLINK-HERETNET-UP-STARLINK-dn"
add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_LANDLINE dst-address-list=WAN_FORCED_HERETNET connection-state=new connection-mark=no-mark new-connection-mark="CM-HERETNET" disabled=no comment="UPLINK-HERETNET-UP-STARLINK-dn"
add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_VSATDISH dst-address-list=WAN_FORCED_HERETNET connection-state=new connection-mark=no-mark new-connection-mark="CM-HERETNET" disabled=no comment="UPLINK-HERETNET-UP-STARLINK-dn"

add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_BALANCED dst-address-list=WAN_FORCED_STARLINK connection-state=new connection-mark=no-mark new-connection-mark="CM-STARLINK" disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_LANDLINE dst-address-list=WAN_FORCED_STARLINK connection-state=new connection-mark=no-mark new-connection-mark="CM-STARLINK" disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_VSATDISH dst-address-list=WAN_FORCED_STARLINK connection-state=new connection-mark=no-mark new-connection-mark="CM-STARLINK" disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"

add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_BALANCED dst-address-list=WAN_FORCED_STARLINK connection-state=new connection-mark=no-mark new-connection-mark="CM-STARLINK" disabled=yes comment="UPLINK-HERETNET-dn-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_LANDLINE dst-address-list=WAN_FORCED_STARLINK connection-state=new connection-mark=no-mark new-connection-mark="CM-STARLINK" disabled=yes comment="UPLINK-HERETNET-dn-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN src-address-list=UPLINK_VSATDISH dst-address-list=WAN_FORCED_STARLINK connection-state=new connection-mark=no-mark new-connection-mark="CM-STARLINK" disabled=yes comment="UPLINK-HERETNET-dn-STARLINK-UP"

add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_BALANCED dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="CM-HERETNET" per-connection-classifier=both-addresses:4/0 disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_BALANCED dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="CM-HERETNET" per-connection-classifier=both-addresses:4/1 disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_BALANCED dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="CM-HERETNET" per-connection-classifier=both-addresses:4/2 disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_BALANCED dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="CM-STARLINK" per-connection-classifier=both-addresses:4/3 disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"

add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_LANDLINE dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="CM-HERETNET" disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_VSATDISH dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="CM-STARLINK" disabled=yes comment="UPLINK-HERETNET-UP-STARLINK-UP"

add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_BALANCED dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="CM-HERETNET" disabled=no comment="UPLINK-HERETNET-UP-STARLINK-dn"
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_LANDLINE dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="CM-HERETNET" disabled=no comment="UPLINK-HERETNET-UP-STARLINK-dn"
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_VSATDISH dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="CM-HERETNET" disabled=no comment="UPLINK-HERETNET-UP-STARLINK-dn"

add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_BALANCED dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="CM-STARLINK" disabled=yes comment="UPLINK-HERETNET-dn-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_VSATDISH dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="CM-STARLINK" disabled=yes comment="UPLINK-HERETNET-dn-STARLINK-UP"
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_LANDLINE dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="CM-STARLINK" disabled=yes comment="UPLINK-HERETNET-dn-STARLINK-UP"

add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_BALANCED dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="CM-MAGTICOM" disabled=yes comment="UPLINK-HERETNET-dn-STARLINK-dn"
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_LANDLINE dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="CM-MAGTICOM" disabled=yes comment="UPLINK-HERETNET-dn-STARLINK-dn"
add chain=prerouting action=mark-connection in-interface-list=LAN dst-address-type=!local src-address-list=UPLINK_VSATDISH dst-address-list=!LAN connection-state=new connection-mark=no-mark new-connection-mark="CM-MAGTICOM" disabled=yes comment="UPLINK-HERETNET-dn-STARLINK-dn"

add chain=prerouting action=mark-routing in-interface-list=LAN src-address-list=LAN dst-address-list=!LAN connection-mark="CM-HERETNET" new-routing-mark="RM-HERETNET"
add chain=prerouting action=mark-routing in-interface-list=LAN src-address-list=LAN dst-address-list=!LAN connection-mark="CM-STARLINK" new-routing-mark="RM-STARLINK"
add chain=prerouting action=mark-routing in-interface-list=LAN src-address-list=LAN dst-address-list=!LAN connection-mark="CM-MAGTICOM" new-routing-mark="RM-MAGTICOM"

add chain=prerouting action=mark-routing in-interface-list=LAN src-address-list=LAN dst-address-list=!LAN connection-mark="CM-HERETNET-DIRECT" new-routing-mark="RM-HERETNET-DIRECT"
add chain=prerouting action=mark-routing in-interface-list=LAN src-address-list=LAN dst-address-list=!LAN connection-mark="CM-STARLINK-DIRECT" new-routing-mark="RM-STARLINK-DIRECT"
add chain=prerouting action=mark-routing in-interface-list=LAN src-address-list=LAN dst-address-list=!LAN connection-mark="CM-MAGTICOM-DIRECT" new-routing-mark="RM-MAGTICOM-DIRECT"

add chain=output action=mark-routing dst-address-list=!LAN connection-mark="CM-HERETNET-DIRECT" new-routing-mark="RM-HERETNET-DIRECT"
add chain=output action=mark-routing dst-address-list=!LAN connection-mark="CM-STARLINK-DIRECT" new-routing-mark="RM-STARLINK-DIRECT"
add chain=output action=mark-routing dst-address-list=!LAN connection-mark="CM-MAGTICOM-DIRECT" new-routing-mark="RM-MAGTICOM-DIRECT"

add chain=forward action=mark-packet in-interface=ether5 out-interface=vlan10 new-packet-mark="PM-HERETNET-MANAGEMENT-DOWNLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=ether5 out-interface=vlan200 new-packet-mark="PM-HERETNET-GUEST-DOWNLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=ether5 out-interface=vlan210 new-packet-mark="PM-HERETNET-FAMILY_01-DOWNLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=ether5 out-interface=vlan220 new-packet-mark="PM-HERETNET-FAMILY_02-DOWNLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=ether5 out-interface=vlan230 new-packet-mark="PM-HERETNET-FAMILY_03-DOWNLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=ether6 out-interface=vlan10 new-packet-mark="PM-STARLINK-MANAGEMENT-DOWNLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=ether6 out-interface=vlan200 new-packet-mark="PM-STARLINK-GUEST-DOWNLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=ether6 out-interface=vlan210 new-packet-mark="PM-STARLINK-FAMILY_01-DOWNLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=ether6 out-interface=vlan220 new-packet-mark="PM-STARLINK-FAMILY_02-DOWNLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=ether6 out-interface=vlan230 new-packet-mark="PM-STARLINK-FAMILY_03-DOWNLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=ether7 out-interface=vlan10 new-packet-mark="PM-MAGTICOM-MANAGEMENT-DOWNLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=ether7 out-interface=vlan200 new-packet-mark="PM-MAGTICOM-GUEST-DOWNLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=ether7 out-interface=vlan210 new-packet-mark="PM-MAGTICOM-FAMILY_01-DOWNLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=ether7 out-interface=vlan220 new-packet-mark="PM-MAGTICOM-FAMILY_02-DOWNLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=ether7 out-interface=vlan230 new-packet-mark="PM-MAGTICOM-FAMILY_03-DOWNLOAD" passthrough=no

add chain=forward action=mark-packet in-interface=vlan10 out-interface=ether5 new-packet-mark="PM-HERETNET-MANAGEMENT-UPLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=vlan200 out-interface=ether5 new-packet-mark="PM-HERETNET-GUEST-UPLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=vlan210 out-interface=ether5 new-packet-mark="PM-HERETNET-FAMILY_01-UPLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=vlan220 out-interface=ether5 new-packet-mark="PM-HERETNET-FAMILY_02-UPLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=vlan230 out-interface=ether5 new-packet-mark="PM-HERETNET-FAMILY_03-UPLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=vlan10 out-interface=ether6 new-packet-mark="PM-STARLINK-MANAGEMENT-UPLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=vlan200 out-interface=ether6 new-packet-mark="PM-STARLINK-GUEST-UPLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=vlan210 out-interface=ether6 new-packet-mark="PM-STARLINK-FAMILY_01-UPLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=vlan220 out-interface=ether6 new-packet-mark="PM-STARLINK-FAMILY_02-UPLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=vlan230 out-interface=ether6 new-packet-mark="PM-STARLINK-FAMILY_03-UPLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=vlan10 out-interface=ether7 new-packet-mark="PM-MAGTICOM-MANAGEMENT-UPLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=vlan200 out-interface=ether7 new-packet-mark="PM-MAGTICOM-GUEST-UPLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=vlan210 out-interface=ether7 new-packet-mark="PM-MAGTICOM-FAMILY_01-UPLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=vlan220 out-interface=ether7 new-packet-mark="PM-MAGTICOM-FAMILY_02-UPLOAD" passthrough=no
add chain=forward action=mark-packet in-interface=vlan230 out-interface=ether7 new-packet-mark="PM-MAGTICOM-FAMILY_03-UPLOAD" passthrough=no

/queue type

add name=FQCODEL-WAN kind=fq-codel
add name=PCQ-DOWNLOAD kind=pcq pcq-classifier=dst-address pcq-rate=0
add name=PCQ-UPLOAD kind=pcq pcq-classifier=src-address pcq-rate=0

/queue tree

add name=QT-HERETNET-UPLOAD parent=ether5 packet-mark=PM-HERETNET-MANAGEMENT-UPLOAD,PM-HERETNET-GUEST-UPLOAD,PM-HERETNET-FAMILY_01-UPLOAD,PM-HERETNET-FAMILY_02-UPLOAD,PM-HERETNET-FAMILY_03-UPLOAD max-limit=100M queue=FQCODEL-WAN
add name=QT-HERETNET-DOWNLOAD parent=global packet-mark=PM-HERETNET-MANAGEMENT-DOWNLOAD,PM-HERETNET-GUEST-DOWNLOAD,PM-HERETNET-FAMILY_01-DOWNLOAD,PM-HERETNET-FAMILY_02-DOWNLOAD,PM-HERETNET-FAMILY_03-DOWNLOAD max-limit=100M queue=FQCODEL-WAN
add name=QT-STARLINK-UPLOAD parent=ether6 packet-mark=PM-STARLINK-MANAGEMENT-UPLOAD,PM-STARLINK-GUEST-UPLOAD,PM-STARLINK-FAMILY_01-UPLOAD,PM-STARLINK-FAMILY_02-UPLOAD,PM-STARLINK-FAMILY_03-UPLOAD max-limit=10M queue=FQCODEL-WAN
add name=QT-STARLINK-DOWNLOAD parent=global packet-mark=PM-STARLINK-MANAGEMENT-DOWNLOAD,PM-STARLINK-GUEST-DOWNLOAD,PM-STARLINK-FAMILY_01-DOWNLOAD,PM-STARLINK-FAMILY_02-DOWNLOAD,PM-STARLINK-FAMILY_03-DOWNLOAD max-limit=200M queue=FQCODEL-WAN
add name=QT-MAGTICOM-UPLOAD parent=ether7 packet-mark=PM-MAGTICOM-MANAGEMENT-UPLOAD,PM-MAGTICOM-GUEST-UPLOAD,PM-MAGTICOM-FAMILY_01-UPLOAD,PM-MAGTICOM-FAMILY_02-UPLOAD,PM-MAGTICOM-FAMILY_03-UPLOAD max-limit=200M queue=FQCODEL-WAN
add name=QT-MAGTICOM-DOWNLOAD parent=global packet-mark=PM-MAGTICOM-MANAGEMENT-DOWNLOAD,PM-MAGTICOM-GUEST-DOWNLOAD,PM-MAGTICOM-FAMILY_01-DOWNLOAD,PM-MAGTICOM-FAMILY_02-DOWNLOAD,PM-MAGTICOM-FAMILY_03-DOWNLOAD max-limit=200M queue=FQCODEL-WAN

add name=QT-MANAGEMENT-DOWNLOAD parent=vlan10 packet-mark=PM-HERETNET-MANAGEMENT-DOWNLOAD,PM-STARLINK-MANAGEMENT-DOWNLOAD,PM-MAGTICOM-MANAGEMENT-DOWNLOAD max-limit=10M queue=PCQ-DOWNLOAD
add name=QT-GUEST-DOWNLOAD parent=vlan200 packet-mark=PM-HERETNET-GUEST-DOWNLOAD,PM-STARLINK-GUEST-DOWNLOAD,PM-MAGTICOM-GUEST-DOWNLOAD max-limit=10M queue=PCQ-DOWNLOAD
add name=QT-FAMILY_01-DOWNLOAD parent=vlan210 packet-mark=PM-HERETNET-FAMILY_01-DOWNLOAD,PM-STARLINK-FAMILY_01-DOWNLOAD,PM-MAGTICOM-FAMILY_01-DOWNLOAD max-limit=200M queue=PCQ-DOWNLOAD
add name=QT-FAMILY_02-DOWNLOAD parent=vlan220 packet-mark=PM-HERETNET-FAMILY_02-DOWNLOAD,PM-STARLINK-FAMILY_02-DOWNLOAD,PM-MAGTICOM-FAMILY_02-DOWNLOAD max-limit=50M queue=PCQ-DOWNLOAD
add name=QT-FAMILY_03-DOWNLOAD parent=vlan230 packet-mark=PM-HERETNET-FAMILY_03-DOWNLOAD,PM-STARLINK-FAMILY_03-DOWNLOAD,PM-MAGTICOM-FAMILY_03-DOWNLOAD max-limit=50M queue=PCQ-DOWNLOAD

add name=QT-MANAGEMENT-UPLOAD parent=global packet-mark=PM-HERETNET-MANAGEMENT-UPLOAD,PM-STARLINK-MANAGEMENT-UPLOAD,PM-MAGTICOM-MANAGEMENT-UPLOAD max-limit=10M queue=PCQ-UPLOAD
add name=QT-GUEST-UPLOAD parent=global packet-mark=PM-HERETNET-GUEST-UPLOAD,PM-STARLINK-GUEST-UPLOAD,PM-MAGTICOM-GUEST-UPLOAD max-limit=2M queue=PCQ-UPLOAD
add name=QT-FAMILY_01-UPLOAD parent=global packet-mark=PM-HERETNET-FAMILY_01-UPLOAD,PM-STARLINK-FAMILY_01-UPLOAD,PM-MAGTICOM-FAMILY_01-UPLOAD max-limit=100M queue=PCQ-UPLOAD
add name=QT-FAMILY_02-UPLOAD parent=global packet-mark=PM-HERETNET-FAMILY_02-UPLOAD,PM-STARLINK-FAMILY_02-UPLOAD,PM-MAGTICOM-FAMILY_02-UPLOAD max-limit=25M queue=PCQ-UPLOAD
add name=QT-FAMILY_03-UPLOAD parent=global packet-mark=PM-HERETNET-FAMILY_03-UPLOAD,PM-STARLINK-FAMILY_03-UPLOAD,PM-MAGTICOM-FAMILY_03-UPLOAD max-limit=25M queue=PCQ-UPLOAD

/ip firewall nat

add chain=srcnat action=masquerade out-interface-list=WAN dst-address-list=!LAN

/ip neighbor discovery-settings

set discover-interface-list=MANAGEMENT

/ip route

add dst-address=51.158.1.21/32 gateway=ether5 comment="RT-HERETNET-health-check"
add dst-address=51.158.1.21/32 blackhole distance=250 comment="BLACKHOLE-RT-HERETNET-health-check"
add dst-address=108.61.210.117/32 gateway=ether6 comment="RT-STARLINK-health-check"
add dst-address=108.61.210.117/32 blackhole distance=250 comment="BLACKHOLE-RT-STARLINK-health-check"
add dst-address=192.168.100.1/32 gateway=ether6 routing-table=RM-STARLINK-DIRECT comment="STATIC-RT-STARLINK-direct"
add dst-address=141.95.207.211/32 gateway=ether7 comment="RT-MAGTICOM-health-check"
add dst-address=141.95.207.211/32 blackhole distance=250 comment="BLACKHOLE-RT-MAGTICOM-health-check"
add dst-address=0.0.0.0/0 gateway=ether5 distance=1 routing-table=main comment="RT-HERETNET-main" disabled=no
add dst-address=0.0.0.0/0 gateway=ether6 distance=2 routing-table=main comment="RT-STARLINK-main" disabled=yes
add dst-address=0.0.0.0/0 gateway=ether7 distance=3 routing-table=main comment="RT-MAGTICOM-main" disabled=yes

add dst-address=0.0.0.0/0 gateway=ether5 distance=1 routing-table=RM-HERETNET comment="RT-HERETNET-uplink" disabled=no
add dst-address=0.0.0.0/0 gateway=ether6 distance=2 routing-table=RM-HERETNET comment="RT-STARLINK-uplink" disabled=yes
add dst-address=0.0.0.0/0 blackhole distance=250 routing-table=RM-HERETNET comment="BLACKHOLE-RT-HERETNET-uplink"

add dst-address=0.0.0.0/0 gateway=ether6 distance=1 routing-table=RM-STARLINK comment="RT-STARLINK-uplink" disabled=yes
add dst-address=0.0.0.0/0 gateway=ether5 distance=2 routing-table=RM-STARLINK comment="RT-HERETNET-uplink" disabled=no
add dst-address=0.0.0.0/0 blackhole distance=250 routing-table=RM-STARLINK comment="BLACKHOLE-RT-STARLINK-uplink"

add dst-address=0.0.0.0/0 gateway=ether7 distance=1 routing-table=RM-MAGTICOM comment="RT-MAGTICOM-uplink" disabled=yes
add dst-address=0.0.0.0/0 blackhole distance=250 routing-table=RM-MAGTICOM comment="BLACKHOLE-RT-MAGTICOM-uplink"

add dst-address=0.0.0.0/0 gateway=ether5 distance=1 routing-table=RM-HERETNET-DIRECT comment="RT-HERETNET-direct"
add dst-address=0.0.0.0/0 blackhole distance=250 routing-table=RM-HERETNET-DIRECT comment="BLACKHOLE-RT-HERETNET-direct"
add dst-address=0.0.0.0/0 gateway=ether6 distance=1 routing-table=RM-STARLINK-DIRECT comment="RT-STARLINK-direct"
add dst-address=0.0.0.0/0 blackhole distance=250 routing-table=RM-STARLINK-DIRECT comment="BLACKHOLE-RT-STARLINK-direct"
add dst-address=0.0.0.0/0 gateway=ether7 distance=1 routing-table=RM-MAGTICOM-DIRECT comment="RT-MAGTICOM-direct"
add dst-address=0.0.0.0/0 blackhole distance=250 routing-table=RM-MAGTICOM-DIRECT comment="BLACKHOLE-RT-MAGTICOM-direct"

/ip settings

set rp-filter=no

/ipv6 settings

set disable-ipv6=yes forward=no accept-router-advertisements=no

/ip dhcp-client

add interface=ether5 add-default-route=no use-peer-dns=no use-peer-ntp=no comment="ether5" script="\n\
:if (\$bound=1) do={\n\
  /ip route set [find where comment~\"^RT-HERETNET\"] gateway=(\$\"gateway-address\" . \"%ether5\")\n\
}\n\
"

add interface=ether6 add-default-route=no use-peer-dns=no use-peer-ntp=no comment="ether6" script="\n\
:if (\$bound=1) do={\n\
  /ip route set [find where comment~\"^RT-STARLINK\"] gateway=(\$\"gateway-address\" . \"%ether6\")\n\
}\n\
"

add interface=ether7 add-default-route=no use-peer-dns=no use-peer-ntp=no comment="ether7" script="\n\
:if (\$bound=1) do={\n\
  /ip route set [find where comment~\"^RT-MAGTICOM\"] gateway=(\$\"gateway-address\" . \"%ether7\")\n\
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
set ssh disabled=no
set winbox disabled=no
set www disabled=no
set www-ssl disabled=yes
set api disabled=no
set api-ssl disabled=yes

/tool bandwidth-server

set enabled=no

/tool mac-server

set allowed-interface-list=MANAGEMENT

/tool mac-server mac-winbox

set allowed-interface-list=MANAGEMENT

/ip traffic-flow

set enabled=yes interfaces=vlan10,vlan200,vlan210,vlan220,vlan230,ether5,ether6,ether7 active-flow-timeout=5m inactive-flow-timeout=30s

/ip traffic-flow ipfix

set bytes=yes dst-address=yes dst-address-mask=yes dst-mac-address=yes dst-port=yes first-forwarded=yes gateway=yes icmp-code=yes icmp-type=yes igmp-type=yes in-interface=yes ip-header-length=yes ip-total-length=yes ipv6-flow-label=yes is-multicast=yes last-forwarded=yes nat-dst-address=yes nat-dst-port=yes nat-events=yes nat-src-address=yes nat-src-port=yes out-interface=yes packets=yes protocol=yes src-address=yes src-address-mask=yes src-mac-address=yes src-port=yes sys-init-time=yes tcp-ack-num=yes tcp-flags=yes tcp-seq-num=yes tcp-window-size=yes tos=yes ttl=yes udp-length=yes

/ip traffic-flow target

add dst-address=172.22.10.2 port=4444 version=ipfix

/tool netwatch

add type=icmp startup-delay=5s interval=5s packet-size=64 packet-count=3 packet-interval=100ms thr-avg=1s timeout=1s comment="HERETNET_health_check" host=51.158.1.21
add type=icmp startup-delay=5s interval=5s packet-size=64 packet-count=3 packet-interval=100ms thr-avg=1s timeout=1s comment="STARLINK_health_check" host=108.61.210.117
add type=icmp startup-delay=60s interval=60s packet-size=64 packet-count=3 packet-interval=100ms thr-avg=1s timeout=1s comment="MAGTICOM_health_check" host=141.95.207.211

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

/ppp secret

add name=telegram-bot password="9045701386:AAG0E0U6fwce3O0VfAm-Opiv0wNwF-jtkfo" comment="-1005849742705" disabled=yes

/system script

add name=wan-health-check policy=read,write,policy,test,sensitive source="\n\
    :global prevWanStatusText\n\
    :global nextWanStatusCounter\n\
    :global nextWanStatusLastTime\n\
\n\
    :if ([:typeof \$prevWanStatusText] = \"nothing\") do={\n\
      :set prevWanStatusText \"UNDEFINED\"\n\
      :set nextWanStatusCounter 0\n\
      :set nextWanStatusLastTime \"UNDEFINED\"\n\
    }\n\
\n\
    \n\
    :local statusTextHERETNET [/tool netwatch get [find where comment=(\"HERETNET_health_check\")] status]\n\
    :local statusTimeHERETNET [/tool netwatch get [find where comment=(\"HERETNET_health_check\")] since]\n\
    :local statusTextSTARLINK [/tool netwatch get [find where comment=(\"STARLINK_health_check\")] status]\n\
    :local statusTimeSTARLINK [/tool netwatch get [find where comment=(\"STARLINK_health_check\")] since]\n\
    :local statusTextMAGTICOM [/tool netwatch get [find where comment=(\"MAGTICOM_health_check\")] status]\n\
    :local statusTimeMAGTICOM [/tool netwatch get [find where comment=(\"MAGTICOM_health_check\")] since]\n\
    :local nextWanStatusText (\"/\" . \$statusTextHERETNET .\"/\" . \$statusTextSTARLINK .\"/\" . \$statusTextMAGTICOM . \"/\")\n\
    :local nextWanStatusTime (\"/\" . \$statusTimeHERETNET .\"/\" . \$statusTimeSTARLINK .\"/\" . \$statusTimeMAGTICOM . \"/\")\n\
\n\
    :if (\$nextWanStatusLastTime != \$nextWanStatusTime) do={\n\
      :set nextWanStatusLastTime \$nextWanStatusTime\n\
      :set nextWanStatusCounter 0\n\
    }\n\
\n\
    :if (\$prevWanStatusText != \$nextWanStatusText) do={\n\
      :set nextWanStatusCounter (\$nextWanStatusCounter + 1)\n\
\n\
      :if (\$nextWanStatusCounter >= 3) do={\n\
\n\
        :if (\$statusTextHERETNET = \"up\") do={\n\
          :if (\$statusTextSTARLINK = \"up\") do={\n\
            # HERETNET-UP-STARLINK-UP\n\
            :log warning \"HERETNET-UP-STARLINK-UP\"\n\
\n\
            /ip route set [find where comment~\"^RT-HERETNET-(main|uplink)\"] disabled=no\n\
            /ip route set [find where comment~\"^RT-STARLINK-(main|uplink)\"] disabled=no\n\
            /ip route set [find where comment~\"^RT-MAGTICOM-(main|uplink)\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-UP-STARLINK-UP\"] disabled=no\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-UP-STARLINK-dn\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-dn-STARLINK-UP\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-dn-STARLINK-dn\"] disabled=yes\n\
            /ip firewall connection remove [find where connection-mark=\"CM-MAGTICOM\"]\n\
\n\
            :local addressMAGTICOM [:tostr [/ip dhcp-client get [find where interface=ether7] address]]\n\
\n\
            :if ([:len \$addressMAGTICOM] > 0) do={\n\
              :set addressMAGTICOM [:pick \$addressMAGTICOM 0 [:find \$addressMAGTICOM \"/\"]]\n\
              /ip firewall connection remove [find where reply-dst-address~(\"^\" . \$addressMAGTICOM . \"(:|\\\$)\")]\n\
            }\n\
          } else={\n\
            # HERETNET-UP-STARLINK-dn\n\
            :log warning \"HERETNET-UP-STARLINK-dn\"\n\
\n\
            /ip route set [find where comment~\"^RT-HERETNET-(main|uplink)\"] disabled=no\n\
            /ip route set [find where comment~\"^RT-STARLINK-(main|uplink)\"] disabled=yes\n\
            /ip route set [find where comment~\"^RT-MAGTICOM-(main|uplink)\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-UP-STARLINK-UP\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-UP-STARLINK-dn\"] disabled=no\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-dn-STARLINK-UP\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-dn-STARLINK-dn\"] disabled=yes\n\
            /ip firewall connection remove [find where connection-mark=\"CM-STARLINK\"]\n\
            /ip firewall connection remove [find where connection-mark=\"CM-MAGTICOM\"]\n\
\n\
            :local addressSTARLINK [:tostr [/ip dhcp-client get [find where interface=ether6] address]]\n\
\n\
            :if ([:len \$addressSTARLINK] > 0) do={\n\
              :set addressSTARLINK [:pick \$addressSTARLINK 0 [:find \$addressSTARLINK \"/\"]]\n\
              /ip firewall connection remove [find where reply-dst-address~(\"^\" . \$addressSTARLINK . \"(:|\\\$)\")]\n\
            }\n\
\n\
            :local addressMAGTICOM [:tostr [/ip dhcp-client get [find where interface=ether7] address]]\n\
\n\
            :if ([:len \$addressMAGTICOM] > 0) do={\n\
              :set addressMAGTICOM [:pick \$addressMAGTICOM 0 [:find \$addressMAGTICOM \"/\"]]\n\
              /ip firewall connection remove [find where reply-dst-address~(\"^\" . \$addressMAGTICOM . \"(:|\\\$)\")]\n\
            }\n\
          }\n\
        } else={\n\
          :if (\$statusTextSTARLINK = \"up\") do={\n\
            # HERETNET-dn-STARLINK-UP\n\
            :log warning \"HERETNET-dn-STARLINK-UP\"\n\
\n\
            /ip route set [find where comment~\"^RT-HERETNET-(main|uplink)\"] disabled=yes\n\
            /ip route set [find where comment~\"^RT-STARLINK-(main|uplink)\"] disabled=no\n\
            /ip route set [find where comment~\"^RT-MAGTICOM-(main|uplink)\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-UP-STARLINK-UP\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-UP-STARLINK-dn\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-dn-STARLINK-UP\"] disabled=no\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-dn-STARLINK-dn\"] disabled=yes\n\
            /ip firewall connection remove [find where connection-mark=\"CM-HERETNET\"]\n\
            /ip firewall connection remove [find where connection-mark=\"CM-MAGTICOM\"]\n\
\n\
            :local addressHERETNET [:tostr [/ip dhcp-client get [find where interface=ether5] address]]\n\
\n\
            :if ([:len \$addressHERETNET] > 0) do={\n\
              :set addressHERETNET [:pick \$addressHERETNET 0 [:find \$addressHERETNET \"/\"]]\n\
              /ip firewall connection remove [find where reply-dst-address~(\"^\" . \$addressHERETNET . \"(:|\\\$)\")]\n\
            }\n\
\n\
            :local addressMAGTICOM [:tostr [/ip dhcp-client get [find where interface=ether7] address]]\n\
\n\
            :if ([:len \$addressMAGTICOM] > 0) do={\n\
              :set addressMAGTICOM [:pick \$addressMAGTICOM 0 [:find \$addressMAGTICOM \"/\"]]\n\
              /ip firewall connection remove [find where reply-dst-address~(\"^\" . \$addressMAGTICOM . \"(:|\\\$)\")]\n\
            }\n\
          } else={\n\
            # HERETNET-dn-STARLINK-dn\n\
            :log warning \"HERETNET-dn-STARLINK-dn\"\n\
\n\
            /ip route set [find where comment~\"^RT-HERETNET-(main|uplink)\"] disabled=yes\n\
            /ip route set [find where comment~\"^RT-STARLINK-(main|uplink)\"] disabled=yes\n\
            /ip route set [find where comment~\"^RT-MAGTICOM-(main|uplink)\"] disabled=no\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-UP-STARLINK-UP\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-UP-STARLINK-dn\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-dn-STARLINK-UP\"] disabled=yes\n\
            /ip firewall mangle set [/ip firewall mangle find where comment=\"UPLINK-HERETNET-dn-STARLINK-dn\"] disabled=no\n\
            /ip firewall connection remove [find where connection-mark=\"CM-HERETNET\"]\n\
            /ip firewall connection remove [find where connection-mark=\"CM-STARLINK\"]\n\
\n\
            :local addressHERETNET [:tostr [/ip dhcp-client get [find where interface=ether5] address]]\n\
\n\
            :if ([:len \$addressHERETNET] > 0) do={\n\
              :set addressHERETNET [:pick \$addressHERETNET 0 [:find \$addressHERETNET \"/\"]]\n\
              /ip firewall connection remove [find where reply-dst-address~(\"^\" . \$addressHERETNET . \"(:|\\\$)\")]\n\
            }\n\
\n\
            :local addressSTARLINK [:tostr [/ip dhcp-client get [find where interface=ether6] address]]\n\
\n\
            :if ([:len \$addressSTARLINK] > 0) do={\n\
              :set addressSTARLINK [:pick \$addressSTARLINK 0 [:find \$addressSTARLINK \"/\"]]\n\
              /ip firewall connection remove [find where reply-dst-address~(\"^\" . \$addressSTARLINK . \"(:|\\\$)\")]\n\
            }\n\
          }\n\
        }\n\
\n\
        :set prevWanStatusText \$nextWanStatusText\n\
        :set nextWanStatusCounter 0\n\
\n\
        :delay 1\n\
\n\
        :local notificationText \"\"\n\
\n\
        # https://www.openutilitytools.com/tools/encoding-codepoint-utf-converter/\n\
        \n\
        :if (\$statusTextHERETNET = \"up\") do={\n\
          :set notificationText (\$notificationText . \"\\E2\\9C\\85 \\F0\\9F\\8F\\A0, HERETNET is UP\\0D\\0A\\0D\\0A\")\n\
        } else={\n\
          :set notificationText (\$notificationText . \"\\E2\\9D\\8C \\F0\\9F\\8F\\A0, HERETNET is down\\0D\\0A\\0D\\0A\")\n\
        }\n\
        :if (\$statusTextSTARLINK = \"up\") do={\n\
          :set notificationText (\$notificationText . \"\\E2\\9C\\85 \\F0\\9F\\93\\A1, STARLINK is UP\\0D\\0A\\0D\\0A\")\n\
        } else={\n\
          :set notificationText (\$notificationText . \"\\E2\\9D\\8C \\F0\\9F\\93\\A1, STARLINK is down\\0D\\0A\\0D\\0A\")\n\
        }\n\
        :if (\$statusTextMAGTICOM = \"up\") do={\n\
          :set notificationText (\$notificationText . \"\\E2\\9C\\85 \\F0\\9F\\93\\B6, MAGTICOM is UP\\0D\\0A\\0D\\0A\")\n\
        } else={\n\
          :set notificationText (\$notificationText . \"\\E2\\9D\\8C \\F0\\9F\\93\\B6, MAGTICOM is down\\0D\\0A\\0D\\0A\")\n\
        }\n\
\n\
        :local telegramPppAccountId [/ppp secret find name=\"telegram-bot\"]\n\
        :local telegramBotToken [/ppp secret get \$telegramPppAccountId password]\n\
        :local telegramChatId   [/ppp secret get \$telegramPppAccountId comment]\n\
        :local notificationBody [:serialize to=json value={\"chat_id\"=\$telegramChatId; text=\"\$notificationText\"}]\n\
\n\
        /tool fetch url=(\"https://api.telegram.org/bot\" . \$telegramBotToken . \"/sendMessage\") \\\n\
            http-method=post \\\n\
            http-header-field=\"Content-Type: application/json\" \\\n\
            http-data=\$notificationBody \\\n\
            idle-timeout=1s \\\n\
            output=none\n\
      }\n\
    }\n\
\n\
    \n\
"

/system scheduler

add name=wan-health-check interval=5s on-event="/system script run wan-health-check" policy=read,write,policy,test,sensitive

/interface bridge set brlan vlan-filtering=yes
