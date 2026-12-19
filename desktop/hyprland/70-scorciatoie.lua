---------------------------------------------------------------
-- Scorciatoie (facoltative: tutto si fa anche col mouse)
---------------------------------------------------------------
hl.config({
  input = {
    kb_layout = imp.tastiera, -- impostazioni.nix
    follow_mouse = 1,
    numlock_by_default = true, -- tastierino numerico acceso, come su Windows
  },
  -- il cursore lo muovi solo tu: non salta nella finestra attivata dal
  -- dock, da ALT + Tab o dalle scorciatoie
  cursor = { no_warps = true },
  -- trascinando una finestra affiancata resta sotto il cursore nel punto
  -- in cui l'hai presa (di serie Hyprland la centra sul cursore)
  binds = { drag_center_window = false },
})

local mod = "SUPER"
hl.bind(mod .. " + RETURN", hl.dsp.exec_cmd("kitty"))
hl.bind(mod .. " + SPACE",  hl.dsp.exec_cmd("vicinae toggle"))  -- barra di ricerca stile Spotlight
hl.bind(mod .. " + E",      hl.dsp.exec_cmd("nautilus"))
hl.bind(mod .. " + Q",      hl.dsp.window.close())
hl.bind(mod .. " + F",      hl.dsp.window.fullscreen())
-- Come su Windows: SUPER+V appunti, SUPER+. emoji, ALT+TAB finestre aperte
hl.bind(mod .. " + V",      hl.dsp.exec_cmd("vicinae cmd launch clipboard:history"))
hl.bind(mod .. " + PERIOD", hl.dsp.exec_cmd("vicinae cmd launch core:search-emojis"))
hl.bind("ALT + TAB",        hl.dsp.exec_cmd("vicinae cmd launch wm:switch-windows"))
-- finestra libera / affiancata; resa libera, se serve si adatta allo spazio
hl.bind(mod .. " + SHIFT + V", hl.dsp.exec_cmd(
  "hyprctl dispatch 'hl.dsp.window.float({ action = \"toggle\" })'; sleep 0.1; adatta-flottante libera"))
-- Come Rectangle sul Mac (CTRL + ALT + ...): la finestra diventa libera e
-- va in una metà, un quarto, tutto lo schermo o al centro (posiziona, in
-- hyprland/default.nix). Sinistra/destra due volte: al monitor accanto.
local function posiziona(tasto, dove)
  hl.bind("CTRL + ALT + " .. tasto, hl.dsp.exec_cmd("posiziona " .. dove))
end
posiziona("left", "sinistra")    posiziona("right", "destra")
posiziona("up", "alto")          posiziona("down", "basso")
posiziona("U", "alto-sinistra")  posiziona("I", "alto-destra")
posiziona("J", "basso-sinistra") posiziona("K", "basso-destra")
posiziona("RETURN", "grande")    posiziona("C", "centro")
-- e torna affiancata
hl.bind("CTRL + ALT + BACKSPACE", hl.dsp.window.float({ action = "disable" }))
-- trascinando una finestra libera, si aggancia ai bordi dello schermo e
-- alle altre finestre
hl.config({ general = { snap = { enabled = true } } })
hl.bind(mod .. " + SHIFT + C",hl.dsp.exec_cmd("hyprpicker -a -n"))       -- prendi un colore dallo schermo (negli appunti)
hl.bind(mod .. " + L",      hl.dsp.exec_cmd("loginctl lock-session"))
-- Screenshot (desktop/screenshot.nix): trascina per un'area o clicca su una finestra
hl.bind("Print",                   hl.dsp.exec_cmd("screenshot"))          -- area o finestra, con editor
hl.bind(mod .. " + SHIFT + S",     hl.dsp.exec_cmd("screenshot"))          -- lo stesso, come su Windows
hl.bind("SHIFT + Print",           hl.dsp.exec_cmd("screenshot appunti"))  -- area o finestra, subito negli appunti
hl.bind("ALT + SHIFT + 2",         hl.dsp.exec_cmd("screenshot appunti"))  -- lo stesso, con le dita del Mac (⌘⇧2)
hl.bind(mod .. " + Print",         hl.dsp.exec_cmd("screenshot schermo"))  -- tutto il monitor, con editor

hl.bind(mod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + down",  hl.dsp.focus({ direction = "down" }))

for i = 1, math.min(9, #imp.monitor.elenco * imp.monitor.workspace) do -- i workspace, come nella barra
  hl.bind(mod .. " + " .. i,         hl.dsp.focus({ workspace = i }))
  hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

-- SUPER + trascina: sposta / ridimensiona da qualsiasi punto della finestra
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
-- SUPER + rotella: cambia workspace
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
-- Tasti multimediali: Spotify, Chrome, VLC...
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
