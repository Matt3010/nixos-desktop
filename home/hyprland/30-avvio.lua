---------------------------------------------------------------
-- Avvio: rimette lo sfondo scelto in Waypaper (home/sfondo.nix)
---------------------------------------------------------------
hl.on("hyprland.start", function()
  hl.exec_cmd("waypaper --restore")
end)
