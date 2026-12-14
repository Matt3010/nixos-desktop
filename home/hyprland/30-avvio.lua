---------------------------------------------------------------
-- Avvio: sfondo (home/sfondo.nix)
---------------------------------------------------------------
hl.on("hyprland.start", function()
  hl.exec_cmd("swaybg -i $HOME/.local/share/sfondo.png -m fill")
end)
