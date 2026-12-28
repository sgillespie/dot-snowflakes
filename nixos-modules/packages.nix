{
  config,
  lib,
  pkgs,
  ...
}: {
  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) (with pkgs; [
      corefonts.pname
      discord.pname
      spotify.pname

      # discord-unwrapped is pulled in by 'discord', but does not have its own entry in
      # nixpkgs
      "discord-unwrapped"
    ]);

  environment.systemPackages = with pkgs;
    [
      # Core utilities
      age
      autoconf
      automake
      bashInteractive
      bat
      binutils
      cryptsetup
      curl
      dig
      dnsutils
      envsubst
      file
      gcc
      gdu
      git
      gnumake
      gnupg
      jq
      lsof
      magic-wormhole
      openssh
      openssl
      neovim
      patchelf
      parted
      pass
      pciutils
      ripgrep
      rsync
      time
      tmux
      unzip
      usbutils
      wget
      whois
      xdg-utils
      zip

      # Useful tools
      bindfs
      direnv
      gh
      just
      opencode
      pam_u2f
      pamtester
      pgcli
      ssh-audit

      # Extras
      fastfetch
      nvchecker
      starship
    ]
    ++ lib.optionals config.services.display-server.enable [
      # GUI apps
      cliphist
      dex
      discord
      evince
      firefox
      ghostty
      grim
      hyprlauncher
      hyprpaper
      kanshi
      kitty
      lxappearance
      mako
      neovide
      rofi
      signal-desktop
      slurp
      spotify
      telegram-desktop
      thunderbird
      tuigreet
      wdisplays
      wl-clipboard
      wlroots

      # Themes
      glib # Provides gsettings
      (catppuccin-gtk.override {
        accents = ["lavender"];
        tweaks = ["rimless"];
        variant = "mocha";
      })
      kanagawa-icon-theme
      tela-icon-theme
      volantes-cursors

      # Virtualization
      debootstrap
    ]
    ++ lib.optionals config.hardware.audio.enable [
      bluetuith
      pulsemixer
    ];

  programs = {
    browserpass.enable = true;
    nix-index-database.comma.enable = true;

    zsh = {
      enable = true;
      autosuggestions.enable = true;
      syntaxHighlighting.enable = true;
      interactiveShellInit = ''
        source "${pkgs.zsh-history-substring-search}/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh"
      '';
    };
  };
}
