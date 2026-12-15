---------------------------------------------------------------
-- Avvio: rimette lo sfondo scelto in Waypaper (home/sfondo.nix) e
-- fa seguire al dock gli eventi delle finestre (home/barra/dock.nix)
---------------------------------------------------------------
hl.on("hyprland.start", function()
  hl.exec_cmd("waypaper --restore")
  hl.exec_cmd("dock ascolta")
end)
