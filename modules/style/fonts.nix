{ pkgs, ... }:
{
  stylix.fonts = with pkgs; {
    serif = {
      name = "Dejavu Serif";
      package = dejavu_fonts;
    };

    sansSerif = {
      name = "Inter";
      package = inter;
    };

    monospace = {
      name = "JetBrainsMono";
      package = jetbrains-mono;
    };

    emoji = {
      package = pkgs.noto-fonts-color-emoji;
      name = "Noto Color Emoji";
    };
  };

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    hermit
    nerd-fonts.symbols-only
  ];
}
