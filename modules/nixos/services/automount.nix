{ config, pkgs, ... }:

let
  mkCifsAutomount =
    { device, credsFile }:
    {
      inherit device;
      fsType = "cifs";
      options = [
        "credentials=${credsFile}"
        "uid=1000"
        "gid=100"
        "file_mode=0644"
        "dir_mode=0755"
        "iocharset=utf8"
        "soft"
        "_netdev"
        "noauto"
        "nofail"
        "x-systemd.automount"
        "x-systemd.idle-timeout=10min"
        "x-systemd.device-timeout=5s"
        "x-systemd.mount-timeout=5s"
      ];
    };
in
{
  systemd.tmpfiles.rules = [
    "d /home/dominik/Pictures/Camera 0755 dominik users -"
    "d /home/dominik/Videos/Camera 0755 dominik users -"
    "d /mnt/wolkestahl 0755 root root -"
    "d /mnt/wolkestahl/Familie 0755 dominik users -"
    "d /mnt/wolkestahl/Dominik 0755 dominik users -"
    "d /mnt/truenas 0755 root root -"
    "d /mnt/truenas/home 0755 dominik users -"
    "d /mnt/truenas/cloud 0755 dominik users -"
    "d /mnt/media 0755 dominik users -"
  ];

  environment.etc."crypttab".text = ''
    bilder UUID=69eb692a-5b5a-495c-97e8-239bf695c6a9 /persist/crypto_keyfile.bin luks,nofail
  '';

  fileSystems = {
    "/home/dominik/Pictures/Camera" = {
      device = "/dev/mapper/bilder";
      fsType = "btrfs";
      options = [
        "subvol=/@images"
        "rw"
        "relatime"
        "ssd"
        "space_cache=v2"
        "users"
        "nofail"
        "x-systemd.device-timeout=100ms"
        "x-systemd.automount"
        "x-systemd.idle-timeout=20min"
      ];
    };

    "/home/dominik/Videos/Camera" = {
      device = "/dev/mapper/bilder";
      fsType = "btrfs";
      options = [
        "subvol=/@videos"
        "rw"
        "relatime"
        "ssd"
        "space_cache=v2"
        "users"
        "nofail"
        "x-systemd.device-timeout=100ms"
        "x-systemd.automount"
        "x-systemd.idle-timeout=20min"
      ];
    };

    "/mnt/wolkestahl/Familie" = mkCifsAutomount {
      device = "//wolkestahl/Familie";
      credsFile = config.sops.templates."smb-wolkestahl-creds".path;
    };

    "/mnt/wolkestahl/Dominik" = mkCifsAutomount {
      device = "//wolkestahl/Dominik";
      credsFile = config.sops.templates."smb-wolkestahl-creds".path;
    };

    "/mnt/truenas/home" = mkCifsAutomount {
      device = "//truenas/home";
      credsFile = config.sops.templates."smb-truenas-creds".path;
    };

    "/mnt/truenas/cloud" = mkCifsAutomount {
      device = "//truenas/cloud";
      credsFile = config.sops.templates."smb-truenas-creds".path;
    };

    "/mnt/media" = {
      device = "192.168.179.10:/mnt/user/media";
      fsType = "nfs";
      options = [
        "nfsvers=4"
        "soft"
        "timeo=50"
        "retrans=2"
        "_netdev"
        "noauto"
        "nofail"
        "x-systemd.automount"
        "x-systemd.idle-timeout=10min"
        "x-systemd.device-timeout=5s"
        "x-systemd.mount-timeout=5s"
      ];
    };
  };

  services.udev.extraRules = ''
    # Ignore the underlying LUKS drive by UUID
    ENV{ID_FS_UUID}=="69eb692a-5b5a-495c-97e8-239bf695c6a9", ENV{UDISKS_IGNORE}="1"

    # Ignore the unlocked mapper device
    KERNEL=="bilder", ENV{UDISKS_IGNORE}="1"
  '';

  services.udisks2.enable = true;
}
