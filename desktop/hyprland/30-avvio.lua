---------------------------------------------------------------
-- Avvio: sfondo animato (desktop/sfondo); quando cambiano le finestre
-- si aggiornano il dock (desktop/barra/dock.nix) e lo sfondo, che si
-- ferma sui monitor coperti
---------------------------------------------------------------
local avviato = false
hl.on("hyprland.start", function()
  avviato = true
  hl.exec_cmd("sfondo")
end)
-- monitor riacceso o collegato dopo l'avvio, o cambiati risoluzione e
-- posizione (nwg-displays): lo sfondo riparte, altrimenti resterebbe
-- disegnato alla grandezza di prima
for _, evento in ipairs({ "monitor.added", "monitor.layout_changed" }) do
  hl.on(evento, function()
    if avviato then hl.exec_cmd("sfondo") end
  end)
end

-- finestra resa flottante (SUPER + SHIFT + V) o aperta flottante più grande dello
-- spazio libero: rimpicciolita e centrata, così non finisce sotto la barra
-- (adatta-flottante, in hyprland/default.nix)
hl.on("window.update_state", function(_, cambi)
  if cambi and cambi.float then hl.exec_cmd("sleep 0.1; adatta-flottante") end
end)
hl.on("window.open", function()
  hl.exec_cmd("sleep 0.2; adatta-flottante")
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
