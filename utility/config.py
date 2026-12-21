from ipaddress import IPv4Address
from ipaddress import IPv4Network
from pydantic.dataclasses import dataclass
from pydantic import Field
from pydantic import TypeAdapter
from typing import Literal
from typing import Optional

UPLINK_TYPE = Literal["UPLINK_BALANCED", "UPLINK_LANDLINE", "UPLINK_VSATDISH", "UPLINK_ISOLATED"]


@dataclass
class ConfigJsonPort:
    type: str
    name: str
    mode: Optional[str] = None
    vlans: Optional[list[int]] = None
    upload_speed: Optional[int] = None
    download_speed: Optional[int] = None
    health_check_target: Optional[str] = None
    dst_domains: list[str] = Field(default_factory=list)
    dst_addresses: list[IPv4Network] = Field(default_factory=list)


@dataclass
class ConfigJsonVLAN:
    id: int
    ipv4_subnet: IPv4Network
    ipv4_subnets: dict[UPLINK_TYPE, IPv4Network]
    ipv4_dhcp_pool_ranges: list[IPv4Network]
    ipv4_dhcp_lease: int


@dataclass
class ConfigJsonIpfix:
    address: IPv4Address
    port: int = Field(default=4739, ge=1, le=65535)


@dataclass
class ConfigJson:
    vlans: dict[str, ConfigJsonVLAN]
    ports: dict[str, ConfigJsonPort]
    ipfix: Optional[ConfigJsonIpfix] = None


@dataclass
class ConfigDataVLAN:
    id: int
    ipv4_subnet: IPv4Network
    ipv4_subnets: dict[UPLINK_TYPE, IPv4Network]
    ipv4_dhcp_pool_ranges: list[IPv4Network]
    ipv4_dhcp_lease: int
    tagged_ports: list[str]
    untagged_ports: list[str]


@dataclass
class ConfigDataLanPort:
    port: str
    name: str
    vlans: list[ConfigDataVLAN]


@dataclass
class ConfigDataWanPort:
    port: str
    mode: str
    name: str
    upload_speed: int
    download_speed: int
    health_check_target: str
    dst_domains: list[str]
    dst_addresses: list[IPv4Network]


@dataclass
class ConfigDataIpfix:
    address: IPv4Address
    port: int


@dataclass
class ConfigData:
    vlans: dict[str, ConfigDataVLAN]
    lan_ports: dict[str, ConfigDataLanPort]
    wan_ports: dict[str, ConfigDataWanPort]
    uplinks: dict[str, ConfigDataWanPort]
    ipfix: Optional[ConfigDataIpfix]


def load_config(path: str) -> ConfigData:
    with open(path) as config_file:
        config_json = TypeAdapter(ConfigJson).validate_json(config_file.read())

    vlans = {}
    vlans_by_id = {}

    for vlan_name, vlan_data in config_json.vlans.items():
        vlan_ipv4_subnet = IPv4Network(vlan_data.ipv4_subnet)
        vlan_ipv4_subnets = {name: IPv4Network(ipv4_subnet) for name, ipv4_subnet in vlan_data.ipv4_subnets.items()}
        vlan_ipv4_dhcp_pool_ranges = [IPv4Network(ipv4_dhcp_pool_range) for ipv4_dhcp_pool_range in vlan_data.ipv4_dhcp_pool_ranges]
        vlan = ConfigDataVLAN(
            vlan_data.id,
            vlan_ipv4_subnet,
            vlan_ipv4_subnets,
            vlan_ipv4_dhcp_pool_ranges,
            vlan_data.ipv4_dhcp_lease,
            [],
            [],
        )
        vlans[vlan_name] = vlan
        vlans_by_id[vlan.id] = vlan

    lan_ports = {}
    wan_ports = {}
    uplinks = {}

    for port_name, port_json in config_json.ports.items():
        if port_json.type == "LAN":
            lan_port = ConfigDataLanPort(port_name, port_json.name, [vlans_by_id[network_index] for network_index in port_json.vlans])
            lan_ports[port_name] = lan_port

            if len(lan_port.vlans) == 1:
                for network in lan_port.vlans:
                    network.untagged_ports.append(port_name)
            else:
                for network in lan_port.vlans:
                    network.tagged_ports.append(port_name)
        elif port_json.type == "WAN":
            if port_json.mode not in ("LANDLINE", "VSATDISH") and (port_json.dst_domains or port_json.dst_addresses):
                raise ValueError(f"{port_name}: dst_domains/dst_addresses are only supported for LANDLINE and VSATDISH uplinks")

            wan_port = ConfigDataWanPort(
                port_name,
                port_json.mode,
                port_json.name,
                port_json.upload_speed,
                port_json.download_speed,
                port_json.health_check_target,
                port_json.dst_domains,
                port_json.dst_addresses,
            )
            wan_ports[port_name] = wan_port
            uplinks[wan_port.mode] = wan_port

    ipfix = ConfigDataIpfix(config_json.ipfix.address, config_json.ipfix.port) if config_json.ipfix else None

    return ConfigData(vlans, lan_ports, wan_ports, uplinks, ipfix)
