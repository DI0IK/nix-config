{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    git
    nix-output-monitor
    nvd
  ];

  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep-since 7d --keep 5";
    };
    flake = "/persist/nix-config";
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
  };

  console = {
    font = "Lat2-Terminus16";
    keyMap = "de";
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
    trusted-users = [
      "root"
      "@wheel"
    ];
  };

  nixpkgs.config.allowUnfree = true;

  time.timeZone = "Europe/Berlin";

  imports = [
    ./boot
    ./security
    ./sops.nix
    ./users/users.nix
    ./impermanence.nix
  ];
}
