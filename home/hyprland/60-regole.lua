---------------------------------------------------------------
-- Finestre di impostazioni sempre flottanti e centrate
---------------------------------------------------------------
hl.window_rule({
  name = "impostazioni-flottanti",
  match = { class = "^(org.pulseaudio.pavucontrol|blueman-manager|nwg-displays)$" },
  float = true,
  center = true,
})
