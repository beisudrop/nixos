{
  inputs,
  self,
  ...
}:
let
  zelelModule =
    {
      pkgs,
      user,
      host,
      ...
    }:
    {
      imports = [
        inputs.home-manager.nixosModules.home-manager
        inputs.nixos-hardware.nixosModules.microsoft-surface-pro-intel
      ]
      ++ (with self.modules.nixos; [
        appimage
        base
        firefoxTapris
        fonts
        noctalia
        ovpn
        ssh
        substituters
        umbriel
        zelelHardware
        wvkbd
      ])
      ++ [
        (
          {
            user,
            host,
            pkgs,
            ...
          }:
          {
            home-manager.extraSpecialArgs = {
              inherit
                inputs
                pkgs
                host
                user
                ;
            };
            home-manager.users.${user} = with self.modules.homeManager; {
              imports = [
                fzf
                gtk
                keepass
                kittyVigne
                nvim
                qt
                system-minimal
                xdg-mime
                yazi
                zelelPackages
                zsh
              ];
            };
          }
        )
        (
          {
            pkgs,
            user,
            ...
          }:
          {
            boot.loader.systemd-boot.enable = true;
            boot.loader.efi.canTouchEfiVariables = true;
            time.hardwareClockInLocalTime = true;
            services.pipewire = {
              enable = true;
              pulse.enable = true;
              alsa.enable = true;
              alsa.support32Bit = true;
            };
            users.users.${user} = {
              isNormalUser = true;
              extraGroups = [
                "wheel"
                "audio"
                "sound"
                "network"
                "storage"
              ];
              shell = pkgs.zsh;
            };
            hardware.graphics.enable = true;
            hardware.microsoft-surface.kernelVersion = "longterm";
            hardware.ipu6.enable = true;
            hardware.ipu6.platform = "ipu6";
            services.v4l2-relayd.instances.ipu6.enable = true;
            services.iptsd = {
              enable = true;
              config = {
                Contacts = {
                  SizeMin = 0.100;
                  SizeMax = 4.000;
                  AspectMin = 1.000;
                  AspectMax = 4.000;
                  ActivationThreshold = 24;
                  DeactivationThreshold = 20;
                  OrientationThresholdMax = 5;
                };
              };
            };
            nix.settings = {
              tarball-ttl = 0;
              trusted-users = [
                "root"
                "tobias"
              ];
            };
            system.stateVersion = "26.05";
          }
        )
      ];
    };
in
{
  flake.modules.nixos.zelel = zelelModule;
  flake.nixosConfigurations.zelel = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = {
      host = "zelel";
      user = "tobias";
    };
    modules = [ zelelModule ];
  };
  flake.nixosConfigurations.zelel-cachix = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = {
      host = "zelel";
      user = "tobias";
    };
    modules = [
      zelelModule
      ({ lib, ... }: {
        nixpkgs.config.allowUnfree = lib.mkForce false;
        hardware.ipu6.enable = lib.mkForce false;
        services.v4l2-relayd.instances.ipu6.enable = lib.mkForce false;
      })
    ];
  };
}
