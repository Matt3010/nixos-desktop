---------------------------------------------------------------
-- Monitor: due Full HD affiancati in automatico.
-- Per sceglierne posizione e risoluzione col mouse usa nwg-displays:
-- salva ~/.config/hypr/monitors.lua, caricato qui sotto.
---------------------------------------------------------------
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
pcall(require, "monitors")
