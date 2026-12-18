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
-- Niente salvaschermo né blocco mentre un video o un gioco è a schermo
-- intero (anche giocando solo col controller)
---------------------------------------------------------------
hl.window_rule({
  name = "niente-riposo-a-schermo-intero",
  match = { class = ".*" },
  idle_inhibit = "fullscreen",
})

---------------------------------------------------------------
-- Workspace: 8 in tutto, 4 per monitor (come nella barra):
-- 1-4 sul monitor sinistro (KB272HL), 5-8 su quello destro (QG271).
-- All'accesso il sinistro parte dall'1, il destro dal 5.
---------------------------------------------------------------
for i = 1, 8 do
  hl.workspace_rule({
    workspace = tostring(i),
    monitor = (i <= 4) and "HDMI-A-1" or "HDMI-A-2",
    default = (i == 1 or i == 5),
  })
end
