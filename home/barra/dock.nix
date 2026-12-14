{ pkgs, lib, ... }:

# Dock in alto al centro, avviato da Hyprland (hyprland.nix)
{
  home.packages = [ pkgs.nwg-dock-hyprland ];

  xdg.configFile."nwg-dock-hyprland/style.css".source = ./dock.css;

  # App fissate nel dock (poi le cambi col tasto destro: "Pin"/"Unpin")
  home.activation.dockPinned = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$HOME/.cache"
    if [ ! -f "$HOME/.cache/nwg-dock-pinned" ]; then
      printf '%s\n' kitty org.gnome.Nautilus google-chrome code phpstorm discord spotify steam > "$HOME/.cache/nwg-dock-pinned"
    fi
  '';
}
