---------------------------------------------------------------
-- Le finestre nuove entrano nella griglia: si ignora la richiesta di
-- aprirsi ingrandite che fanno alcune app (es. il secondo terminale), che
-- coprirebbe le altre. Ingrandire resta possibile: pallino verde, doppio
-- clic sulla barra del titolo (comandi di Hyprland, non dell'app).
-- È la regola della configurazione d'esempio di Hyprland.
---------------------------------------------------------------
hl.window_rule({
  name = "niente-ingrandite-all-apertura",
  match = { class = ".*" },
  suppress_event = "maximize",
})

---------------------------------------------------------------
-- Finestre di impostazioni sempre flottanti e centrate
---------------------------------------------------------------
hl.window_rule({
  name = "impostazioni-flottanti",
  -- la classe deve combaciare tutta: .* davanti e dietro perché alcune app
  -- hanno un prefisso o un suffisso (es. "org.pulseaudio.pavucontrol",
  -- ".blueman-manager-wrapped")
  match = { class = ".*(pavucontrol|blueman-manager|nwg-displays|hyprpolkitagent).*" },
  float = true,
  center = true,
})
-- Le finestre di impostazioni si aprirebbero piccolissime (500x400), con
-- schede e scritte tagliate: grandi quasi metà schermo (la richiesta della
-- password resta piccola)
hl.window_rule({
  name = "impostazioni-grandi",
  match = { class = ".*(pavucontrol|blueman-manager|nwg-displays).*" },
  size = "monitor_w*0.45 monitor_h*0.6",
})

---------------------------------------------------------------
-- Niente blocco né monitor spenti mentre un video è a schermo intero
---------------------------------------------------------------
hl.window_rule({
  name = "niente-blocco-a-schermo-intero",
  match = { class = ".*" },
  idle_inhibit = "fullscreen",
})

---------------------------------------------------------------
-- Workspace: 4 per monitor (impostazioni.nix, monitor): 1-4 sul primo
-- dell'elenco, 5-8 sul secondo... All'accesso ognuno parte dal suo primo.
-- Un monitor che non è nell'elenco funziona lo stesso, senza workspace suoi.
---------------------------------------------------------------
local n = imp.monitor.workspace
for m, desc in ipairs(imp.monitor.elenco) do
  for j = 1, n do
    hl.workspace_rule({
      workspace = tostring((m - 1) * n + j),
      monitor = "desc:" .. desc,
      default = (j == 1),
    })
  end
end
