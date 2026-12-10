{ lib, pkgs, ... }:

{
  # GNOME Network Displays: Miracast (Wi-Fi Display) and Google Cast (Chromecast)
  # The package automatically bundles its required GStreamer runtime plugins.
  networking.networkmanager.package = pkgs.networkmanager.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./nm-p2p-fix.patch ];
  });

  # NixOS runs wpa_supplicant as an unprivileged `wpa_supplicant` user, while
  # org.freedesktop.NetworkManager.conf denies send_destination="org.freedesktop.NetworkManager"
  # for non-root users (only allowing org.freedesktop.DBus.Properties). Allow wpa_supplicant
  # to deliver D-Bus signals (DeviceFound, GroupStarted, etc.) to NetworkManager.
  services.dbus.packages = [
    (pkgs.writeTextDir "share/dbus-1/system.d/wpa-supplicant-to-nm.conf" ''
      <!DOCTYPE busconfig PUBLIC
       "-//freedesktop//DTD D-BUS Bus Configuration 1.0//EN"
       "http://www.freedesktop.org/standards/dbus/1.0/busconfig.dtd">
      <busconfig>
        <policy user="wpa_supplicant">
          <allow send_destination="org.freedesktop.NetworkManager"
                 send_type="signal"/>
        </policy>
      </busconfig>
    '')
  ];

  # NixOS's wpa_supplicant module restarts wpa_supplicant.service on any wlan netdev add/remove,
  # which kills wpa_supplicant mid-handshake when Wi-Fi Direct creates p2p-* virtual interfaces.
  services.udev.extraRules = lib.mkAfter ''
    ACTION=="add|remove", SUBSYSTEM=="net", KERNEL=="p2p-*", ENV{DEVTYPE}=="wlan", RUN="${lib.getExe' pkgs.coreutils "true"}"
  '';

  environment.systemPackages = [
    (pkgs.gnome-network-displays.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [ ./gnd-p2p-pin.patch ];
    }))
  ];

  # Avahi daemon for mDNS / DNS-SD (zero-configuration networking)
  # Essential for discovering Google Cast and Miracast over Infrastructure (MICE) displays on the local Wi-Fi.
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # Network ports and trusted interfaces for wireless screen mirroring
  networking.firewall = {
    # 7236 = Miracast RTSP control channel; 7250 = Miracast alternate RTSP
    allowedTCPPorts = [
      7236
      7250
    ];

    # 5353 = mDNS service discovery; 7236 = Miracast control/status
    allowedUDPPorts = [
      5353
      7236
    ];

    # Dynamic ephemeral ports used by GStreamer and the Chromecast HTTP streaming server
    allowedTCPPortRanges = [
      {
        from = 32768;
        to = 60999;
      }
    ];
    allowedUDPPortRanges = [
      {
        from = 32768;
        to = 60999;
      }
    ];

    # Trust virtual Wi-Fi Direct peer-to-peer interfaces
    trustedInterfaces = [
      "p2p-wl+"
      "p2p-+"
    ];
  };
}
