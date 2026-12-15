---------------------------------------------------------------
-- Avvio: sfondo animato (home/sfondo); quando cambiano le finestre
-- si aggiornano il dock (home/barra/dock.nix) e lo sfondo, che si
-- ferma sui monitor coperti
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

local function finestreCambiate()
  hl.exec_cmd("pkill -RTMIN+10 waybar; sfondo finestre")
end
for _, evento in ipairs({ "window.open", "window.active", "window.fullscreen",
    "window.update_state", "window.move_to_workspace", "window.minimize",
    "workspace.active", "workspace.special_active" }) do
  hl.on(evento, finestreCambiate)
end
-- alla chiusura la finestra sparisce dall'elenco un attimo dopo
hl.on("window.close", function()
  hl.exec_cmd("pkill -RTMIN+10 waybar; sleep 0.3; sfondo finestre")
end)
