{ den, ... }:
{
  # the graphical session: niri + Noctalia, one concern per file in modules/desktop/
  den.aspects.profile-desktop = {
    includes = [
      den.aspects.desktop-niri
      den.aspects.desktop-niri-home
      den.aspects.desktop-niri-xwayland
      den.aspects.desktop-agent-runtime
      den.aspects.desktop-niri-binds
      den.aspects.desktop-niri-window-rules
      den.aspects.desktop-niri-workspaces
      den.aspects.desktop-niri-focus-follows-mouse
      den.aspects.desktop-niri-blur
      den.aspects.desktop-fonts
      den.aspects.desktop-terminal
      den.aspects.desktop-browser
      den.aspects.desktop-files
      den.aspects.desktop-pdf
      den.aspects.desktop-craftapps
      den.aspects.desktop-text-editor
      den.aspects.desktop-images
      den.aspects.desktop-screen-mirror
      den.aspects.desktop-gtk-theme
      den.aspects.profile-comms
      den.aspects.desktop-obsidian
      den.aspects.desktop-proton
      den.aspects.desktop-minopanda
      den.aspects.desktop-onedrive
      den.aspects.desktop-localsend
      den.aspects.desktop-audio
      den.aspects.desktop-audio-mixer
      den.aspects.desktop-easyeffects
      den.aspects.desktop-power
      den.aspects.desktop-bluetooth
      den.aspects.desktop-noctalia
      den.aspects.desktop-greeter
      den.aspects.desktop-vm
    ];
  };
}
