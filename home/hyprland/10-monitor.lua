---------------------------------------------------------------
-- Monitor: due Full HD affiancati in automatico, ognuno alla sua
-- risoluzione più alta e, a parità, alla frequenza più alta ("highres":
-- oggi 1920x1080 a 75 e 100 Hz, domani 144 Hz senza cambiare niente).
-- Non "highrr": sceglie la frequenza prima della risoluzione e sull'Acer
-- KB272HL prendeva 1024x768 a 75,03 Hz invece di 1920x1080 a 75,00 Hz.
-- Per sceglierne posizione e risoluzione col mouse usa nwg-displays:
-- salva ~/.config/hypr/monitors.conf nel vecchio formato di Hyprland
-- (monitor=NOME,MODO,POSIZIONE,SCALA), letto qui sotto riga per riga.
-- Un ~/.config/hypr/monitors.lua scritto a mano vale anche lui.
---------------------------------------------------------------
hl.monitor({ output = "", mode = "highres", position = "auto", scale = 1 })

local f = io.open(os.getenv("HOME") .. "/.config/hypr/monitors.conf")
if f then
  for riga in f:lines() do
    local nome, modo, pos, scala =
      riga:match("^%s*monitor%s*=%s*([^,]+),%s*([^,]+),%s*([^,]+),%s*([^,%s]+)")
    if nome then
      hl.monitor({ output = nome, mode = modo, position = pos, scale = tonumber(scala) or 1 })
    end
  end
  f:close()
end
pcall(require, "monitors")

-- Niente Adaptive Sync (FreeSync/G-Sync): i monitor sono in HDMI e su Linux
-- la GTX 1060 lo fa solo in DisplayPort. Con un cavo DisplayPort si può
-- attivare nei giochi a schermo intero con:
--   hl.config({ misc = { vrr = 3 } })
