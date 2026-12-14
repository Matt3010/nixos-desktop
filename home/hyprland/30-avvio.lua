---------------------------------------------------------------
-- Avvio: sfondo (home/sfondo.nix) e dock in alto (home/barra/dock.nix)
---------------------------------------------------------------
hl.on("hyprland.start", function()
  hl.exec_cmd("swaybg -i $HOME/.local/share/sfondo.png -m fill")
  hl.exec_cmd("nwg-dock-hyprland -p top -i 28 -mt 8")
end)
