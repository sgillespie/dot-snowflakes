{pkgs, ...}: {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  boot = {
    splash.enable = true;

    loader = {
      efi.canTouchEfiVariables = true;

      grub = {
        enable = true;
        device = "nodev";
        efiSupport = true;
      };
    };
  };

  networking = {
    hostName = "sean-work";
    networkmanager.enable = true;
    firewall.checkReversePath = false;
    firewall.trustedInterfaces = [
      "ve-+"
      "incusbr0"
    ];
    nftables.enable = true;
  };

  services = {
    display-server.enable = true;
    sshd.enable = true;
    udisks2.enable = true;

    protonmail-bridge = {
      enable = true;
      logLevel = "info";
      path = [pkgs.pass];
    };

    hydra = {
      enable = true;
      hydraURL = "http://localhost:3000";
      notificationSender = "sgillespie@sean-work.home";
      port = 3000;
      useSubstitutes = true;
    };
  };

  hardware = {
    audio.enable = true;
    powerManagement.enable = true;
  };

  virtualisation.incus = {
    enable = true;
    ui.enable = true;
  };
  users.users.sgillespie.extraGroups = ["incus-admin"];

  security.pam.u2f.enable = true;
  environment.etc."u2f_keys".source = ./u2f_keys;
  environment.systemPackages = with pkgs; [
    wireguard-tools
    proton-vpn
  ];

  # This option defines the first version of NixOS you have installed on this particular
  # machine, and is used to maintain compatibility with application data (e.g. databases)
  # created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see
  # https://nixos.org/manual/nixos/stable/#sec-upgrading for how to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would
  # make to your configuration, and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or
  # https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11"; # Did you read the comment?
}
