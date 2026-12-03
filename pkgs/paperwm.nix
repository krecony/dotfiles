{
  paperwm,
  lib,
  fetchFromGitHub,
}:
if paperwm.version != "148" then
  lib.warn "nixpkgs now provides paperwm build ${paperwm.version}, override in pkgs/paperwm.nix is no longer needed and can be removed" paperwm
else
  paperwm.overrideAttrs (
    finalAttrs: _: {
      version = "51.0.0";
      src = fetchFromGitHub {
        owner = "paperwm";
        repo = "PaperWM";
        tag = "v${finalAttrs.version}";
        hash = "sha256-m01roFOC/iGHWlKer6X/Qn+MWDl6NJ1YG0KPz3IiqH4=";
      };
      installPhase = ''
        runHook preInstall
        extensionDir="$out/share/gnome-shell/extensions/${paperwm.extensionUuid}"
        mkdir -p "$extensionDir"
        cp --parents *.js *.ui config/user.{js,css} resources/* schemas/*.xml schemas/gschemas.compiled \
          metadata.json stylesheet.css LICENSE "$extensionDir"
        runHook postInstall
      '';
    }
  )
