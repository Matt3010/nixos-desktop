---------------------------------------------------------------
-- Finestre di impostazioni sempre flottanti e centrate
---------------------------------------------------------------
hl.window_rule({
  name = "impostazioni-flottanti",
  -- senza ^ e $: su NixOS alcune app hanno la classe con un prefisso o un
  -- suffisso (es. ".blueman-manager-wrapped")
  match = { class = "(pavucontrol|blueman-manager|nwg-displays|hyprpolkitagent)" },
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
