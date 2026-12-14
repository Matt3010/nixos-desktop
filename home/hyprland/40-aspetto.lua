---------------------------------------------------------------
-- Aspetto
---------------------------------------------------------------
hl.config({
  general = {
    gaps_in = 6,
    gaps_out = 12,
    border_size = 2,
    col = {
      active_border = "rgba(89b4faaa)",
      inactive_border = "rgba(31324400)",
    },
    resize_on_border = true, -- ridimensiona trascinando il bordo
    layout = "dwindle",
  },
  decoration = {
    rounding = 12,
    inactive_opacity = 0.94,
    shadow = {
      enabled = true,
      range = 20,
      render_power = 3,
      color = 0x66000000,
    },
    blur = {
      enabled = true,
      size = 8,
      passes = 2,
    },
  },
  animations = { enabled = true },
  dwindle = { preserve_split = true },
  misc = {
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    force_default_wallpaper = 0,
  },
})

hl.curve("dolce", { type = "bezier", points = { {0.25, 0.9}, {0.3, 1} } })
hl.animation({ leaf = "windows",    enabled = true, speed = 4, bezier = "dolce", style = "popin 85%" })
hl.animation({ leaf = "fade",       enabled = true, speed = 4, bezier = "dolce" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "dolce", style = "slide" })
