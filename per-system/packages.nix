_parts: {
  perSystem = {pkgs, ...}: {
    packages = rec {
      agent-sandbox-env = pkgs.buildEnv {
        name = "agent-sandbox-env";

        paths = with pkgs; [
          bash
          cacert
          coreutils
          curl
          findutils
          git
          gnugrep
          gnused
          less
          pi-coding-agent
          ripgrep
          wget
        ];
      };

      mk-agent-env = pkgs.writeScriptBin "mk-agent-env" ''
        # Add the toolchain
        STATE=$HOME/.local/state/agent-sandbox
        mkdir -p "$STATE"
        rm -f "$STATE/env"
        ln -s "${agent-sandbox-env}" "$STATE/env"

        # Pin the project toolchain
        PROJECT=$1
        nix print-dev-env "$PROJECT" --profile "$STATE/devshell" > "$STATE/devshell-env.sh"

        # Push it to the container
        incus file push "$STATE/devshell-env.sh" agent-sandbox/opt/sandbox/devshell-env.sh
        incus config set agent-sandbox environment.PATH="$(readlink -f "$STATE/env")/bin"
        incus config device set agent-sandbox work source="$(realpath $PROJECT)"
      '';

      agent-sandbox = pkgs.writeScriptBin "abox" ''
        STATE=$HOME/.local/state/agent-sandbox

        incus exec agent-sandbox \
          --user 1000 \
          --cwd /workspace \
          -- "$(readlink -f "$STATE/env")/bin/bash" \
          -c 'source /opt/sandbox/devshell-env.sh; exec '$@'''
      '';
    };
  };
}
