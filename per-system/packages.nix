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

      mk-agent-inst = pkgs.writeScriptBin "mk-agent-inst" ''
        set -e -o pipefail

        incus info agent-sandbox > /dev/null 2>&1
        if [[ "$?" -eq "0" ]]; then
          incus delete --force agent-sandbox
        fi

        ## Create the container
        incus launch images:alpine/3.21 agent-sandbox
        # Create agent user
        incus exec agent-sandbox -- \
          adduser -D -u $(id -u) agent
        # Create work dirs
        incus exec agent-sandbox -- \
          mkdir -p /workspace /opt/sandbox /home/agent/.pi/agent

        incus config set agent-sandbox \
          environment.HOME=/home/agent
        incus config set agent-sandbox \
          environment.GIT_CONFIG_GLOBAL=/home/agent/.gitconfig

        ## Create storage devices
        # Attach the host nix store
        incus config device add agent-sandbox nixstore disk \
          source=/nix/store \
          path=/nix/store \
          readonly=true
        # Attach the current directory to /workspace
        incus config device add agent-sandbox work disk \
          source="$PWD" \
          path=/workspace \
          shift=true
        # Attach 
        incus config device add agent-sandbox agentdir disk \
          source="$HOME/.pi/agent" \
          path=/home/agent/.pi/agent \
          shift=true
      '';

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
          --user "$(id -u)" \
          --cwd /workspace \
          -- "$(readlink -f "$STATE/env")/bin/bash" \
          -c 'source /opt/sandbox/devshell-env.sh; exec '$@'''
      '';
    };
  };
}
