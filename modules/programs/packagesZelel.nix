{
  flake.modules.homeManager.zelelPackages =
    {
      pkgs,
      inputs,
      ...
    }:
    {
      home.packages = with pkgs; [
        v4l-utils
        pciutils
        libcamera
        jq
        mpv
        pwvucontrol
        qt6.qtwayland
        qt6Packages.qt6ct
        onlyoffice-desktopeditors
        jellyfin-desktop
        inputs.hexecute.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    };
}
