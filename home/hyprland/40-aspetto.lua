---------------------------------------------------------------
-- Aspetto, stile terminale: angoli appena arrotondati, bordi sottili
-- sempre visibili, niente ombre né sfocature
---------------------------------------------------------------
hl.config({
  general = {
    -- valori in impostazioni.nix / colori.nix
    gaps_in = imp.aspetto.spazioTraFinestre,
    gaps_out = imp.aspetto.spazioDalBordo,
    border_size = imp.aspetto.bordo,
    col = {
      active_border = imp.colori.accento,
      inactive_border = imp.colori.bordo,
    },
    resize_on_border = true, -- ridimensiona trascinando il bordo
    layout = "dwindle",
  },
  decoration = {
    rounding = imp.aspetto.arrotondamento,
    shadow = { enabled = false },
    blur = { enabled = false },
  },
  animations = { enabled = true },
  dwindle = { preserve_split = true },
  misc = {
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    force_default_wallpaper = 0,
  },
})

-- Animazioni brevi e secche
hl.curve("secca", { type = "bezier", points = { {0.2, 1}, {0.3, 1} } })
hl.animation({ leaf = "windows",    enabled = true, speed = 2.5, bezier = "secca", style = "popin 95%" })
hl.animation({ leaf = "fade",       enabled = true, speed = 2.5, bezier = "secca" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3,   bezier = "secca", style = "slide" })
