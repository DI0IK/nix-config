{ pkgs, ... }:

{
  fonts.fontconfig.enable = true;
  home.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    # JRK / DRK Corporate Design fonts
    quicksand
    merriweather
    open-sans
    liberation_ttf
  ];
}
