{
  description = "nizu - framework 16";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    helium = {
      url = "github:indyandie/helium-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { self
    , nixpkgs
    , nixos-hardware
    , nixpkgs-unstable
    , helium
      # inputs
    , ...
    }@attrs:
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = attrs // {
          ifFw16 = true;
        };
        modules = [
          {
            disabledModules = [ "services/networking/mullvad-vpn.nix" ];
            imports = [
              (nixpkgs-unstable + "/nixos/modules/services/networking/mullvad-vpn.nix")
            ];
            nixpkgs.overlays = [
              (final: prev: {
                # unstable = nixpkgs-unstable.legacyPackages.${prev.system};
                # OR

                # use this variant if unfree packages are needed:
                unstable = import nixpkgs-unstable {
                  # inherit prev.system;
                  inherit (final.stdenv.hostPlatform) system;
                  # 25.11 evaluation warning: 'system' has been renamed to/replaced by 'stdenv.hostPlatform.system'
                  # https://discourse.nixos.org/t/how-to-fix-evaluation-warning-system-has-been-renamed-to-replaced-by-stdenv-hostplatform-system/72120/5
                  config.allowUnfree = true;
                };
              })
            ];

            environment.systemPackages = [
              helium.packages.x86_64-linux.default
            ];
          }
          nixos-hardware.nixosModules.framework-16-7040-amd
          ./configuration.nix
          ./nizu/nizu.nix

          ./nizu/fw-16-7040-amd.nix
          ./nizu/hyprland.nix
          ./nizu/steam.nix
          ./nizu/vpn.nix
          ./nizu/yubi.nix
        ];
      };
    };
}
