{ config, lib, ... }:

let
  homeServerIps = [
    "192.168.178.21" # wolkestahl
    "192.168.179.101" # truenas
    "192.168.179.10" # nfs media server
  ];
in
{
  sops.secrets.wg-private-key = { };

  networking.wg-quick.interfaces.wg0 = {
    autostart = true;
    address = [
      "172.30.32.20/32"
      "fd86:ea04:1115::20/128"
    ];
    mtu = 1280;
    privateKeyFile = config.sops.secrets.wg-private-key.path;

    # Exclude internal / private subnets and multicast from the VPN tunnel,
    # while still routing the home NASes through wg0 when away from home:
    # - Priority 50: if the home subnet (192.168.178.0/23) is directly connected in table main,
    #   route directly over the local interface (suppress_prefixlength 0 ignores the default route).
    # - Priority 60: otherwise, route the NAS IPs through wg0 (table 51820).
    # - Priority 100: all other private/local subnets and mDNS bypass wg0.
    postUp = ''
      ${lib.concatMapStringsSep "\n      " (
        ip: "ip rule add to ${ip}/32 table main suppress_prefixlength 0 priority 50"
      ) homeServerIps}
      ${lib.concatMapStringsSep "\n      " (
        ip: "ip rule add to ${ip}/32 table 51820 priority 60"
      ) homeServerIps}
      ip rule add to 10.0.0.0/8 table main priority 100
      ip rule add to 192.168.0.0/16 table main priority 100
      ip rule add to 224.0.0.0/4 table main priority 100
    '';

    postDown = ''
      ${lib.concatMapStringsSep "\n      " (
        ip: "ip rule del to ${ip}/32 table main suppress_prefixlength 0 priority 50 || true"
      ) homeServerIps}
      ${lib.concatMapStringsSep "\n      " (
        ip: "ip rule del to ${ip}/32 table 51820 priority 60 || true"
      ) homeServerIps}
      ip rule del to 10.0.0.0/8 table main priority 100 || true
      ip rule del to 192.168.0.0/16 table main priority 100 || true
      ip rule del to 224.0.0.0/4 table main priority 100 || true
    '';

    peers = [
      {
        publicKey = "xp2zUi4Dx1wSQwZq3mKL7RwOIKFc9G12LyzinAj/8C4=";
        endpoint = "217.154.87.4:1194";
        allowedIPs = [
          "0.0.0.0/0"
          "::0/0"
        ];
        persistentKeepalive = 25;
      }
    ];
  };
}
