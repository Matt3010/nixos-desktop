---------------------------------------------------------------
-- Aspetto, stile terminale: angoli appena arrotondati, bordi sottili
-- sempre visibili, niente ombre né sfocature
---------------------------------------------------------------
hl.config({
  general = {
    gaps_in = 4,
    gaps_out = 8,
    border_size = 1,
    col = {
      active_border = "rgb(89b4fa)",
      inactive_border = "rgb(45475a)",
    },
    resize_on_border = true, -- ridimensiona trascinando il bordo
    layout = "dwindle",
  },
  decoration = {
    rounding = 6, -- angoli delle finestre leggermente arrotondati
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
