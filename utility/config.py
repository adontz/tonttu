from ipaddress import IPv4Address
from ipaddress import IPv4Network
from dataclasses import field
from pydantic.dataclasses import dataclass
from pydantic import Field
from pydantic import TypeAdapter
from typing import Annotated
from typing import Literal
from typing import Optional
from typing import Union

RATE_PATTERN = r"^(0|[1-9][0-9]*[kMG]?)$"  # "0" = unlimited
IDENTITY_PATTERN = r"^[A-Za-z0-9][A-Za-z0-9._-]*$"
TELEGRAM_USERNAME_PATTERN = r"^[A-Za-z][A-Za-z0-9_]{1,29}[Bb][Oo][Tt]$"  # Telegram bot usernames: 5-32 chars, end in "bot"
TELEGRAM_API_TOKEN_PATTERN = r"^[0-9]+:[A-Za-z0-9_-]{30,}$"  # "<bot id>:<secret>", as issued by @BotFather
WAN_NAME_PATTERN = r"^[A-Za-z][A-Za-z0-9]*$"  # used inside script variable names: no "_" or "-"
WAN_MODE = Literal["LANDLINE", "VSATDISH", "MOBILE5G"]
UPLINK_TYPE = Literal["UPLINK_BALANCED", "UPLINK_LANDLINE", "UPLINK_VSATDISH", "UPLINK_ISOLATED"]


@dataclass
class ConfigJsonLanPort:
    type: Literal["LAN"]
    name: str
    vlans: list[int]


@dataclass
class ConfigJsonWanPort:
    type: Literal["WAN"]
    name: Annotated[str, Field(pattern=WAN_NAME_PATTERN)]
    icon_utf8: Annotated[str, Field(min_length=1)]
    upload_speed: Annotated[int, Field(ge=1)]  # Mbit/s
    download_speed: Annotated[int, Field(ge=1)]  # Mbit/s
    mode: WAN_MODE
    # fra-de-ping.vultr.com
    # ping.online.net
    # proof.ovh.net
    health_check_target: Optional[IPv4Address] = None
    health_check_interval: Optional[int] = None
    forced_destination_domain_names: list[str] = Field(default_factory=list)
    forced_destination_ipv4_networks: list[IPv4Network] = Field(default_factory=list)
    static_management_routes: list[IPv4Network] = Field(default_factory=list)


@dataclass
class ConfigJsonVLAN:
    id: int
    ipv4_subnet: IPv4Network
    ipv4_subnets: dict[UPLINK_TYPE, IPv4Network]
    ipv4_dhcp_pool_ranges: list[IPv4Network]
    ipv4_dhcp_lease: int
    download_limit: str = Field(pattern=RATE_PATTERN)
    upload_limit: str = Field(pattern=RATE_PATTERN)


@dataclass
class ConfigJsonIpfix:
    address: IPv4Address
    port: int = Field(default=4739, ge=1, le=65535)


@dataclass
class ConfigJsonTelegram:
    username: Annotated[str, Field(pattern=TELEGRAM_USERNAME_PATTERN)]
    api_token: Annotated[str, Field(pattern=TELEGRAM_API_TOKEN_PATTERN, repr=False)]
    chat_id: int


@dataclass
class ConfigJson:
    identity: Annotated[str, Field(pattern=IDENTITY_PATTERN)]
    status_up_utf8: Annotated[str, Field(min_length=1)]
    status_down_utf8: Annotated[str, Field(min_length=1)]
    vlans: dict[str, ConfigJsonVLAN]
    ports: dict[str, Annotated[Union[ConfigJsonLanPort, ConfigJsonWanPort], Field(discriminator="type")]]
    telegram: ConfigJsonTelegram
    ipfix: Optional[ConfigJsonIpfix] = None


@dataclass
class ConfigDataVLAN:
    id: int
    ipv4_subnet: IPv4Network
    ipv4_subnets: dict[UPLINK_TYPE, IPv4Network]
    ipv4_dhcp_pool_ranges: list[IPv4Network]
    ipv4_dhcp_lease: int
    download_limit: str
    upload_limit: str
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
    mode: WAN_MODE
    name: str
    icon_utf8: str
    upload_speed: int
    download_speed: int
    health_check_target: IPv4Address
    health_check_interval: int
    forced_destination_domain_names: list[str]
    forced_destination_ipv4_networks: list[IPv4Network]
    static_management_routes: list[IPv4Network]


@dataclass
class ConfigDataIpfix:
    address: IPv4Address
    port: int


@dataclass
class ConfigDataTelegram:
    username: str
    api_token: str = field(repr=False)
    chat_id: int


@dataclass
class ConfigData:
    identity: str
    status_up_utf8: str
    status_down_utf8: str
    vlans: dict[str, ConfigDataVLAN]
    lan_ports: dict[str, ConfigDataLanPort]
    wan_ports: dict[str, ConfigDataWanPort]
    uplinks: dict[str, ConfigDataWanPort]
    ipfix: Optional[ConfigDataIpfix]
    telegram: ConfigDataTelegram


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
            vlan_data.download_limit,
            vlan_data.upload_limit,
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
            if port_json.mode not in ("LANDLINE", "VSATDISH") and (port_json.forced_destination_domain_names or port_json.forced_destination_ipv4_networks):
                raise ValueError(f"{port_name}: forced_destination_domain_names/forced_destination_ipv4_networks are only supported for LANDLINE and VSATDISH uplinks")

            wan_port = ConfigDataWanPort(
                port_name,
                port_json.mode,
                port_json.name,
                port_json.icon_utf8,
                port_json.upload_speed,
                port_json.download_speed,
                port_json.health_check_target,
                port_json.health_check_interval,
                port_json.forced_destination_domain_names,
                port_json.forced_destination_ipv4_networks,
                port_json.static_management_routes,
            )
            wan_ports[port_name] = wan_port
            uplinks[wan_port.mode] = wan_port

    ipfix = ConfigDataIpfix(config_json.ipfix.address, config_json.ipfix.port) if config_json.ipfix else None
    telegram = ConfigDataTelegram(config_json.telegram.username, config_json.telegram.api_token, config_json.telegram.chat_id)

    return ConfigData(
        config_json.identity,
        config_json.status_up_utf8,
        config_json.status_down_utf8,
        vlans,
        lan_ports,
        wan_ports,
        uplinks,
        ipfix,
        telegram,
    )
