---------------------------------------------------------------
-- Avvio: sfondo animato (desktop/sfondo); quando cambiano le finestre
-- si aggiornano il dock (desktop/barra/dock.nix) e lo sfondo, che si
-- ferma sui monitor coperti
---------------------------------------------------------------
local avviato = false
hl.on("hyprland.start", function()
  avviato = true
  -- prima di tutto la schermata di blocco: è anche la schermata di accesso
  -- (desktop/login.nix), così il desktop dietro non si vede mai. Prima
  -- ancora parte il portachiavi, così la password lo sblocca
  -- (sistema/portachiavi.nix)
  hl.exec_cmd("busctl --user call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus StartServiceByName su org.freedesktop.secrets 0")
  hl.exec_cmd("hyprlock")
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

-- finestra aperta flottante più grande dello spazio libero: rimpicciolita
-- e centrata, così non finisce sotto la barra (adatta-flottante, in
-- hyprland/default.nix).
-- Non sull'evento "diventata flottante": scatta anche mentre trascini una
-- finestra affiancata, e la sposterebbe sotto il cursore.
hl.on("window.open", function(finestra)
  hl.exec_cmd("sleep 0.2; adatta-flottante " .. finestra.address)
end)

local function finestreCambiate()
  hl.exec_cmd("pkill -RTMIN+10 waybar; sfondo finestre")
end
for _, evento in ipairs({ "window.open", "window.active", "window.fullscreen",
    "window.update_state", "window.move_to_workspace", "window.minimize",
    "workspace.active", "workspace.special_active" }) do
  hl.on(evento, finestreCambiate)
end
-- alla chiusura la finestra sparisce dall'elenco un attimo dopo: si aspetta,
-- se no il dock la vedrebbe ancora aperta
hl.on("window.close", function()
  hl.exec_cmd("sleep 0.3; pkill -RTMIN+10 waybar; sfondo finestre")
end)
