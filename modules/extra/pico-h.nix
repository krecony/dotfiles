{ config, lib, ... }:
with lib;
let
  cfg = config.extra.pico-h;
in
{
  options.extra.pico-h.enable = mkEnableOption "enables udev rules for rootles pico-h programming";

  config = mkIf cfg.enable {
    services.udev.extraRules = ''
      			SUBSYSTEM=="usb", ATTR{idVendor}=="2e8a", ATTR{idProduct}=="0003", MODE="0666"
      			SUBSYSTEM=="usb", ATTR{idVendor}=="2e8a", ATTR{idProduct}=="000a", MODE="0666"
      		'';
  };
}
