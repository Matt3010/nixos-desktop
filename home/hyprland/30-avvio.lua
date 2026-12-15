---------------------------------------------------------------
-- Avvio: sfondo animato (home/sfondo) e dock aggiornato a ogni
-- finestra aperta, chiusa o attivata (home/barra/dock.nix)
---------------------------------------------------------------
local avviato = false
hl.on("hyprland.start", function()
  avviato = true
  hl.exec_cmd("sfondo")
end)
-- monitor riacceso o collegato dopo l'avvio: lo sfondo riparte anche su quello
hl.on("monitor.added", function()
  if avviato then hl.exec_cmd("sfondo") end
end)

local function aggiornaDock()
  hl.exec_cmd("pkill -RTMIN+10 waybar")
end
hl.on("window.open", aggiornaDock)
hl.on("window.close", aggiornaDock)
hl.on("window.active", aggiornaDock)
