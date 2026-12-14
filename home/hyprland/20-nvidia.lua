---------------------------------------------------------------
-- NVIDIA GTX 1060
---------------------------------------------------------------
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")

-- cursore software: evita il cursore invisibile su NVIDIA
hl.config({
  cursor = { no_hardware_cursors = true },
})
