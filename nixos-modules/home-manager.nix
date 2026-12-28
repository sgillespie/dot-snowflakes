{ inputs, packages, ...}: {
  home-manager = {
    useUserPackages = true;

    extraSpecialArgs = {
      inherit inputs packages;
    };

    users.sgillespie = {
      imports = [
        ../home-configurations/desktop.nix
      ];
    };
  };
}
