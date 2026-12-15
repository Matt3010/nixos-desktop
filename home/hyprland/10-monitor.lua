---------------------------------------------------------------
-- Monitor: due Full HD affiancati in automatico, ognuno alla sua
-- frequenza più alta ("highrr": oggi 75 e 100 Hz, domani 144 Hz
-- senza cambiare niente).
-- Per sceglierne posizione e risoluzione col mouse usa nwg-displays:
-- salva ~/.config/hypr/monitors.lua, caricato qui sotto.
---------------------------------------------------------------
hl.monitor({ output = "", mode = "highrr", position = "auto", scale = 1 })
pcall(require, "monitors")
