final: prev: {
  gnomeExtensions = prev.gnomeExtensions // {
    advanced-media-controller = final.callPackage ./advanced-media-controller.nix {
      inherit (prev.gnomeExtensions) advanced-media-controller;
    };
    copyous = final.callPackage ./copyous.nix {
      inherit (prev.gnomeExtensions) copyous;
    };
    # Portal build 148 predates GNOME 51. Resume following nixpkgs on the next update.
    paperwm = final.callPackage ./paperwm.nix {
      inherit (prev.gnomeExtensions) paperwm;
    };
  };
  pianobooster = final.callPackage ./pianobooster.nix {
    inherit (prev) pianobooster;
  };
}
