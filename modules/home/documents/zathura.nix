{
  pkgs,
  lib,
  inputs,
  ...
}:

let
  mkNixPak = inputs.nixpak.lib.nixpak {
    inherit (pkgs) lib;
    inherit pkgs;
  };

  sandboxed = mkNixPak {
    config = { sloth, ... }: {
      app.package = pkgs.zathura;
      flatpak.appId = "org.pwmt.zathura";

      bubblewrap = {
        network = false; # Complete network isolation for security

        bind.rw = [
          (sloth.concat' sloth.homeDir "/.local/share/zathura")
          (sloth.env "XDG_RUNTIME_DIR")
        ];

        bind.ro = [
          "/run/current-system/sw/share"
          "/tmp"
          "/tmp/.X11-unix"
          "/etc/fonts"
          "/etc/machine-id"
          "/etc/localtime"
          "/run/opengl-driver"
          (sloth.concat' sloth.homeDir "/Downloads")
          (sloth.concat' sloth.homeDir "/Documents")
          (sloth.concat' sloth.homeDir "/projects")
          (sloth.concat' sloth.homeDir "/sync")
          (sloth.concat' sloth.homeDir "/.config/zathura")
          (sloth.concat' sloth.homeDir "/.config/gtk-3.0")
          (sloth.concat' sloth.homeDir "/.config/dconf")
          (sloth.concat' sloth.homeDir "/.config/fontconfig")
          (sloth.concat' sloth.homeDir "/.local/share/fonts")
          (sloth.concat' sloth.homeDir "/.icons")
        ];

        bind.dev = [
          "/dev/dri"
          "/dev/shm"
        ];
      };

      dbus.enable = true;
      dbus.policies = {
        "org.freedesktop.DBus" = "talk";
        "org.freedesktop.portal.*" = "talk";
        "org.a11y.Bus" = "talk";
      };
    };
  };
in
{
  home.persistence."/persist".directories = [
    ".local/share/zathura"
  ];

  programs.zathura = {
    enable = true;
    package = lib.mkForce null;
    options = {
      selection-clipboard = "clipboard";
      adjust-open = "best-fit";
      window-title-basename = true;
      statusbar-home-tilde = true;
      scroll-page-aware = true;
    };
  };

  xdg.mimeApps = {
    enable = lib.mkDefault true;
    defaultApplications = {
      "application/pdf" = [ "org.pwmt.zathura-pdf-mupdf.desktop" ];
      "application/x-pdf" = [ "org.pwmt.zathura-pdf-mupdf.desktop" ];
      "application/oxps" = [ "org.pwmt.zathura-pdf-mupdf.desktop" ];
      "application/epub+zip" = [ "org.pwmt.zathura-pdf-mupdf.desktop" ];
      "application/postscript" = [ "org.pwmt.zathura-ps.desktop" ];
      "image/vnd.djvu" = [ "org.pwmt.zathura-djvu.desktop" ];
      "application/x-cbr" = [ "org.pwmt.zathura-cb.desktop" ];
      "application/x-cbz" = [ "org.pwmt.zathura-cb.desktop" ];
    };
  };

  home.packages = [ sandboxed.config.env ];
}
