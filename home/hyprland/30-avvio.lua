---------------------------------------------------------------
-- Avvio: sfondo animato (home/sfondo) e dock aggiornato a ogni
-- finestra aperta, chiusa o attivata (home/barra/dock.nix)
---------------------------------------------------------------
hl.on("hyprland.start", function()
  hl.exec_cmd("sfondo")
end)

local function aggiornaDock()
  hl.exec_cmd("pkill -RTMIN+10 waybar")
end
hl.on("window.open", aggiornaDock)
hl.on("window.close", aggiornaDock)
hl.on("window.active", aggiornaDock)
