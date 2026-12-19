---------------------------------------------------------------
-- Monitor: affiancati in automatico, ognuno alla risoluzione più alta e, a
-- parità, alla frequenza più alta ("highres").
-- Non "highrr": sceglie la frequenza prima della risoluzione e sull'Acer
-- KB272HL prendeva 1024x768 a 75,03 Hz invece di 1920x1080 a 75,00 Hz.
-- nwg-displays salva ~/.config/hypr/monitors.conf nel vecchio formato di
-- Hyprland (monitor=NOME,MODO,POSIZIONE,SCALA), letto qui sotto riga per
-- riga. Un ~/.config/hypr/monitors.lua scritto a mano vale anche lui.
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

