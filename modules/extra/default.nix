{ mkImports, ... }: {
  imports = mkImports [
    ./usb-blaster.nix
    ./pico-h.nix
  ];
}
