---------------------------------------------------------------
-- NVIDIA GTX 1060
---------------------------------------------------------------
-- Le variabili per i driver sono in modules/nvidia.nix, valgono per
-- tutte le app.

-- cursore software: evita il cursore invisibile su NVIDIA
hl.config({
  cursor = { no_hardware_cursors = true },
})
