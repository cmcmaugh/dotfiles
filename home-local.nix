{ config, pkgs, ... }:

let
  proxyPath = "${config.xdg.configHome}/ssh/ssm-ssh-proxy.sh";
  codexPinned = pkgs.callPackage ./codex.nix { };
  spotifyPlayerPackage = pkgs.spotify-player.overrideAttrs (old: {
    buildFeatures =
      builtins.filter (feature: feature != "rodio-backend") (old.buildFeatures or [ ])
      ++ [ "pulseaudio-backend" ];
    cargoBuildFeatures =
      builtins.filter (feature: feature != "rodio-backend") (old.cargoBuildFeatures or [ ])
      ++ [ "pulseaudio-backend" ];
    buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.libpulseaudio ];
  });
in
{
  imports = [
    ./home-common.nix
    ./vscode.nix
  ];

  home.packages = with pkgs; [
    android-tools
    xsel
    codexPinned
    playerctl
    nerd-fonts.hack
    alacritty
    gh
    glow
    graphviz
    plantuml
    wl-clipboard
    opentofu
    packer
    awscli2
    ssm-session-manager-plugin
    nodejs_20
    taskjuggler
    nixfmt
    jdk21
    ruff
    mypy
    (python312.withPackages (
      ps: with ps; [
        ipython
        tox
        cryptography
      ]
    ))
    (writeShellScriptBin "toxu" ''
      # Keep the Home Manager keyring ahead of project virtualenvs. uv uses it
      # to obtain short-lived CodeArtifact credentials through AWS.
      export PATH="${config.home.homeDirectory}/.nix-profile/bin:/usr/bin:/bin:$PATH"
      export UV_KEYRING_PROVIDER=subprocess
      export UV_INDEX_CODEARTIFACT_SENSORLOG_USERNAME=aws
      unset UV_INDEX_CODEARTIFACT_SENSORLOG_PASSWORD
      exec ${pkgs.uv}/bin/uvx --from tox==4.59.0 --with tox-uv==1.36.0 tox "$@"
    '')
  ];

  home.file.".codex/AGENTS.md".source = ./codex/AGENTS.md;

  programs.zsh.shellAliases = {
    terraform = "tofu";
  };

  xdg.configFile."ssh/ssm-ssh-proxy.sh" = {
    source = pkgs.replaceVars ./ssh/ssm-ssh-proxy.sh {
      aws = "${pkgs.awscli2}/bin";
      plugin = "${pkgs.ssm-session-manager-plugin}/bin";
    };
    executable = true;
  };

  programs.ssh.matchBlocks."*.aws" = {
    user = "conor";
    identitiesOnly = true;
    identityFile = "${config.home.homeDirectory}/.ssh/id_rsa";
    serverAliveInterval = 30;
    serverAliveCountMax = 3;
    proxyCommand = "${proxyPath} %h %p";
  };

  programs."spotify-player" = {
    enable = true;
    package = spotifyPlayerPackage;
  };

  programs.alacritty = {
    enable = true;
    settings = {
      font = {
        size = 9;

        normal = {
          family = "Hack Nerd Font Mono";
          style = "Medium";
        };

        bold = {
          family = "Hack Nerd Font Mono";
          style = "Heavy";
        };

        italic = {
          family = "Hack Nerd Font Mono";
          style = "Medium Italic";
        };

        bold_italic = {
          family = "Hack Nerd Font Mono";
          style = "Heavy Italic";
        };
      };

      terminal.shell = {
        program = "${pkgs.zsh}/bin/zsh";
      };
    };
  };

  fonts.fontconfig.enable = true;
}
