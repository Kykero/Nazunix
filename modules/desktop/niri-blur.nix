# Background blur behind every window and behind Noctalia's surfaces
# (niri >= 26.04, background-effect). Blur only shows through the
# translucent parts of a surface: an opaque window looks unchanged.
#
# niri-flake's settings have no background-effect yet, so the rules are
# appended as raw KDL nodes to the document rendered from
# programs.niri.settings (options...config.default); defining
# programs.niri.config replaces that default, hence the explicit ++.
#
# Layers: Noctalia publishes its own blur regions (ext-background-effect),
# following the shapes it draws. The rule only turns xray off, so they blur
# the windows beneath them, not only the wallpaper. No "blur true" here: it
# blurs the whole surface, and a bar hidden with Mod+B keeps its surface
# mapped, so the blur would linger.
{ inputs, ... }:
{
  den.aspects.desktop-niri-blur.provides.to-users.homeManager =
    { options, ... }:
    let
      inherit (inputs.niri.lib.kdl) plain leaf;
    in
    {
      programs.niri.config = options.programs.niri.config.default ++ [
        (plain "window-rule" [
          (plain "background-effect" [ (leaf "blur" true) ])
        ])
        (plain "layer-rule" [
          (leaf "match" {
            namespace = "^noctalia-(bar-[^\"]+|notification|panel|attached-panel|osd)$";
          })
          (plain "background-effect" [
            (leaf "xray" false)
          ])
        ])
      ];
    };
}
