{
  lib,
  config,
  pkgs,
  mkImports,
  ...
}:
with lib;
let
  cfg = config.core;
in
{
  imports = mkImports [
    ./system.nix
    ./nix.nix
    ./sound.nix
    ./nvidia.nix
    ./boot.nix
    ./bluetooth.nix
    ./sleep.nix
    ./intel.nix
    ./wayland.nix
  ];

  options.core = {
    user = mkOption {
      type = types.str;
      default = "";
      description = ''
        The username used throughout the system
        for example for home-manager
      '';
    };
    flakePath = mkOption {
      type = types.str;
      default = "/etc/nixos";
      description = "path to your nixos config";
    };
    shell = mkOption {
      type = types.enum [
        "zsh"
      ];
      default = "zsh";
      description = "system shell";
    };
    capabilities = mkOption {
      type = types.listOf (
        types.enum [
          "basic"
          "desktop"
          "gaming"
          "development"
          "server"
        ]
      );
      default = [ "basic" ];
      description = ''
        The capabilities the system has. Each capability enables some
        opinionated modules and settings.
      '';
    };
  };

  config =
    let
      shellPackage = if cfg.shell == "zsh" then pkgs.zsh else pkgs.bash;
    in
    {
      assertions = [
        {
          assertion = cfg.user != "";
          message = "A username must be set";
        }
      ];

      users = {
        defaultUserShell = shellPackage;
        mutableUsers = false;
        users = {
          ${cfg.user} = {
            isNormalUser = true;
            useDefaultShell = true;
            extraGroups = [
              "networkmanager"
              "wheel"
            ];
          };
        };
      };

      system.preSwitchChecks.passwordFile =
        let
          filePath = config.users.users.${cfg.user}.hashedPasswordFile;
        in
        mkIf (filePath != null) ''
          file=${lib.escapeShellArg filePath}

          if [[ ! -f "$file" || -L "$file" || ! -s "$file" ]]; then
          	echo "Password file is missing, empty or invalid" >&2
          	exit 1
          fi

          if [[ ! "$(${pkgs.coreutils}/bin/stat -c '%u:%a' -- "$file")" =~ ^0:(400|600)$ ]]; then
          	echo "Password file must be owned by root with mode 0400 or 0600" >&2
          	exit 1
          fi

          if ! ${pkgs.gnugrep}/bin/grep -q '[^[:space:]]' -- "$file"; then
          	echo "Password file contains no password hash" >&2
          	exit 1
          fi
        '';
    };
}
