{
  advanced-media-controller,
  lib,
}:
if advanced-media-controller.version != "44" then
  lib.warn "Check whether Advanced Media Controller build ${advanced-media-controller.version} still needs the slider cleanup patch" advanced-media-controller
else
  advanced-media-controller.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      # Stop the animation timer before Clutter disposes the slider's drawing area.
      substituteInPlace utils/ui/MediaControls.js \
        --replace-fail \
        'this._progressSlider?.stopPositionUpdate();' \
        'this._progressSlider?.destroy();
            this._progressSlider = null;'
    '';
  })
