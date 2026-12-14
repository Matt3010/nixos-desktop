---------------------------------------------------------------
-- Finestre di impostazioni sempre flottanti e centrate
---------------------------------------------------------------
hl.window_rule({
  name = "impostazioni-flottanti",
  match = { class = "^(org.pulseaudio.pavucontrol|blueman-manager|nm-connection-editor|nwg-look|nwg-displays)$" },
  float = true,
  center = true,
})
