{
  inputs,
  withSystem,
  ...
}: let
  system = "x86_64-linux";
in {
  flake = {
    homeModules.overrides = {
      targets.genericLinux.enable = true;
    };

    homeConfigurations."sgillespie@sean-archlinux" = withSystem system ({
      config,
      pkgs,
      ...
    }:
      inputs.home-manager.lib.homeManagerConfiguration {
        inherit pkgs;

        # Pass inputs to home-manager config
        extraSpecialArgs = {
          inherit inputs;
          inherit (config) packages;
        };

        modules = [
          ../../home-configurations/desktop.nix
          inputs.self.homeModules.overrides
        ];
      });
  };
}
