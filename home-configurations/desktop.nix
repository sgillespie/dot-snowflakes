{
  config,
  inputs,
  lib,
  packages,
  pkgs,
  ...
}: let
  inherit (pkgs.hostPlatform) system;
in {
  imports = [
    ./base.nix
  ];

  nixpkgs.config = {
    allowUnfreePredicate = pkg:
      builtins.elem (lib.getName pkg) (with pkgs; [
        claude-code.pname
        slack.pname
        ventoy.pname
      ]);

    permittedInsecurePackages = with pkgs; [
      ventoy.name
    ];
  };

  home = {
    file = {
      "${config.xdg.binHome}/pinentry".source = "${pkgs.pinentry-rofi}/bin/pinentry-rofi";
    };

    # Brave isn't in pacman official repositories, so install it from nixpkgs
    packages = with pkgs; [
      # These packages aren't in official repositories, so we install it from nixpkgs
      bluetuith
      brave
      claude-code
      (iamb.overrideAttrs (_ : { dontCargoUseSystemLibs = true; }))
      neovim-remote
      nil
      passepartui
      pi-coding-agent
      pinentry-rofi
      # No longer in nixpkgs
      # rofi-pass
      ssh-to-age
      slack
      ventoy-full

      inputs.tomato-slicer.packages.${system}."tomato-slicer:exe:tomato-slicer"
      packages.agent-sandbox-env
      packages.mk-agent-inst
      packages.mk-agent-env
      packages.agent-sandbox
    ];
  };

  programs = {
    nix-index-database.comma.enable = true;
  };
}

