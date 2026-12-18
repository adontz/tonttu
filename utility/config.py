from ipaddress import IPv4Address
from ipaddress import IPv4Network
from pydantic.dataclasses import dataclass
from pydantic import TypeAdapter
from typing import Optional


@dataclass
class ConfigJsonPort:
    type: str
    name: str
    mode: Optional[str] = None
    vlans: Optional[list[int]] = None
    upload_speed: Optional[int] = None
    download_speed: Optional[int] = None
    health_check_target: Optional[str] = None


@dataclass
class ConfigJson:
    ipv4_base_address: str
    ipv4_subnets: dict[str, str]
    ipv4_dhcp_pool_ranges: list[str]
    networks: dict[str, int]
    ports: dict[str, ConfigJsonPort]


@dataclass
class ConfigDataNetwork:
    vlan: int
    ipv4_subnet: IPv4Network
    ipv4_subnets: dict[str, IPv4Network]
    ipv4_dhcp_pool_ranges: list[IPv4Network]
    tagged_ports: list[str]
    untagged_ports: list[str]


@dataclass
class ConfigDataLanPort:
    port: str
    name: str
    networks: list[ConfigDataNetwork]


@dataclass
class ConfigDataWanPort:
    port: str
    mode: str
    name: str
    upload_speed: int
    download_speed: int
    health_check_target: str


@dataclass
class ConfigData:
    ipv4_network: IPv4Network
    networks: dict[str, ConfigDataNetwork]
    lan_ports: dict[str, ConfigDataLanPort]
    wan_ports: dict[str, ConfigDataWanPort]
    uplinks: dict[str, ConfigDataWanPort]


def load_config(path: str) -> ConfigData:
    with open(path) as config_file:
        config_json = TypeAdapter(ConfigJson).validate_json(config_file.read())

    ipv4_base_address = IPv4Address(config_json.ipv4_base_address)
    networks = {}
    vlans = {}

    for network_name, network_index in config_json.networks.items():
        network_ipv4_base_address = ipv4_base_address + 256 * network_index

        network_ipv4_dhcp_pool_ranges = []

        for ipv4_dhcp_pool_range in config_json.ipv4_dhcp_pool_ranges:
            offset, prefix = ipv4_dhcp_pool_range.split("/")
            network_ipv4_dhcp_pool_ranges.append(IPv4Network(f"{network_ipv4_base_address + int(offset)}/{prefix}"))

        network_subnets = {}

        for subnet_name, subnet_suffix in config_json.ipv4_subnets.items():
            offset, prefix = subnet_suffix.split("/")
            network_subnets[subnet_name] = IPv4Network(f"{network_ipv4_base_address + int(offset)}/{prefix}")

        network = ConfigDataNetwork(
            network_index,
            IPv4Network(f"{network_ipv4_base_address}/24"),
            network_subnets,
            network_ipv4_dhcp_pool_ranges,
            [],
            [],
        )
        networks[network_name] = network
        vlans[network_index] = network

    lan_ports = {}
    wan_ports = {}
    uplinks = {}

    for port_name, port_json in config_json.ports.items():
        if port_json.type == "LAN":
            lan_port = ConfigDataLanPort(port_name, port_json.name, [vlans[network_index] for network_index in port_json.vlans])
            lan_ports[port_name] = lan_port

            if len(lan_port.networks) == 1:
                for network in lan_port.networks:
                    network.untagged_ports.append(port_name)
            else:
                for network in lan_port.networks:
                    network.tagged_ports.append(port_name)
        elif port_json.type == "WAN":
            wan_port = ConfigDataWanPort(
                port_name, port_json.mode, port_json.name, port_json.upload_speed, port_json.download_speed, port_json.health_check_target
            )
            wan_ports[port_name] = wan_port
            uplinks[wan_port.mode] = wan_port

    return ConfigData(IPv4Network(config_json.ipv4_base_address + "/16"), networks, lan_ports, wan_ports, uplinks)
