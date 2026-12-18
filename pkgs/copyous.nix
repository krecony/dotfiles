{
  copyous,
  fetchurl,
  lib,
}:
let
  highlightJs = fetchurl {
    url = "https://cdnjs.cloudflare.com/ajax/libs/highlight.js/11.11.1/es/highlight.min.js";
    hash = "sha256-eGWDmUnwdk2eCiHjEaTixCYz7q7oyl7BJ7hkOFZXMf4=";
  };
in
copyous.overrideAttrs (old: {
  postPatch =
    (old.postPatch or "")
    + (
      if copyous.version != "12" then
        lib.warn "Check whether Copyous build ${copyous.version} still needs the signal tracking patch" ""
      else
        ''
          # Match the owner passed to entry.disconnectObject(this) during teardown.
          substituteInPlace lib/ui/items/textItem.js \
            --replace-fail \
            "entry.connectObject('notify::content', this.updateTextInfo.bind(this));" \
            "entry.connectObject('notify::content', this.updateTextInfo.bind(this), this);"
        ''
    );

  postInstall = (old.postInstall or "") + ''
    install -Dm444 ${highlightJs} "$out/share/gnome-shell/extensions/${copyous.extensionUuid}/highlight.min.js"
  '';
})
