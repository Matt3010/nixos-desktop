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

---------------------------------------------------------------
-- Niente salvaschermo né blocco mentre un video o un gioco è a schermo
-- intero (anche giocando solo col controller)
---------------------------------------------------------------
hl.window_rule({
  name = "niente-riposo-a-schermo-intero",
  match = { class = ".*" },
  idle_inhibit = "fullscreen",
})
