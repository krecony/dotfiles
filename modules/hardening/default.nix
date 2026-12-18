{
  config,
  lib,
  mkImports,
  inputs,
  ...
}:
with lib;
let
  cfg = config.hardening;
in
{
  options.hardening = {
    disableSUIDs = mkOption {
      type = types.bool;
      default = false;
      description = ''
        disables SUID on executables that can be used for privelage escalation
      '';
    };
    replaceSudoWithRun0 = mkOption {
      type = types.bool;
      default = false;
      description = ''
        disables sudo (use run0 instead)
      '';
    };
  };

  imports = mkImports [
    ./sops.nix
    ./clamav.nix
    inputs.nix-mineral.nixosModules.nix-mineral
  ];

  config = mkMerge [
    (mkIf config.nix-mineral.enable {
      # the kicksecure modification of the value gets concatted with the nixpkgs definition and we get two values
      # this causes a warning in the journal, this simply fixes the warning, the assignment worked regardless
      systemd.services.jitterentropy.serviceConfig.LimitMEMLOCK = lib.mkForce "2M";
    })
    {
      services.usbguard = {
        enable = true;
        implicitPolicyTarget = "block"; # block devices that don't match policy
        presentDevicePolicy = "apply-policy"; # apply policy to devices present before start of daemon
        insertedDevicePolicy = "apply-policy"; # apply policy to devices conncted after start of daemon
        presentControllerPolicy = "keep"; # keep usb controllers present before start of daemon
        dbus.enable = true;
        IPCAllowedUsers = [ "root" ];
        IPCAllowedGroups = [ ];
      };

      security = {
        pam.services.login.allowNullPassword = mkForce false;
        wrappers = mkIf cfg.disableSUIDs (mkMerge [
          {
            su.enable = lib.mkForce false;
            sudoedit.enable = lib.mkForce false;
            sg.enable = lib.mkForce false;
            mount.enable = lib.mkForce false;
            umount.enable = lib.mkForce false;
            pkexec.setuid = lib.mkForce false;
            newgrp.setuid = lib.mkForce false;
          }
          (mkIf config.programs.fuse.enable {
            # these wrappers only exist (with a source) when fuse is enabled,
            # so only override their setuid bit then to avoid a sourceless wrapper
            fusermount.enable = lib.mkForce false;
            fusermount3.enable = lib.mkForce false;
          })
          (mkIf (!config.virtualisation.podman.enable) {
            # for rootless podman
            newgidmap.setuid = lib.mkForce false;
            newuidmap.setuid = lib.mkForce false;
          })
        ]);
      };
    }
  ];
}
