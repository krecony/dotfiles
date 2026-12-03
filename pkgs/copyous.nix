{ copyous, fetchurl }:
let
  highlightJs = fetchurl {
    url = "https://cdnjs.cloudflare.com/ajax/libs/highlight.js/11.11.1/es/highlight.min.js";
    hash = "sha256-eGWDmUnwdk2eCiHjEaTixCYz7q7oyl7BJ7hkOFZXMf4=";
  };
in
copyous.overrideAttrs (old: {
  postInstall = (old.postInstall or "") + ''
    install -Dm444 ${highlightJs} "$out/share/gnome-shell/extensions/${copyous.extensionUuid}/highlight.min.js"
  '';
})
