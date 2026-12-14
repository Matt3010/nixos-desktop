---------------------------------------------------------------
-- Barre del titolo (plugin hyprbars)
-- Pulsanti della barra del titolo (da destra): chiudi, ingrandisci, riduci
-- Trascina la barra per spostare la finestra, doppio clic per ingrandirla
---------------------------------------------------------------
hl.config({
  plugin = {
    hyprbars = {
      bar_height = 24,
      bar_color = "rgb(181825)",
      bar_text_font = "JetBrainsMono Nerd Font",
      bar_text_size = 10,
      bar_text_align = "left",
      bar_padding = 10,
      bar_button_padding = 8,
      bar_part_of_window = true,
      bar_precedence_over_border = true,
      on_double_click = "hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = \"maximized\" })'",
    },
  },
})

hl.plugin.hyprbars.add_button({
  bg_color = "rgb(f38ba8)", fg_color = "rgb(1e1e2e)", size = 13, icon = "",
  action = "hyprctl dispatch 'hl.dsp.window.close()'",
})
hl.plugin.hyprbars.add_button({
  bg_color = "rgb(a6e3a1)", fg_color = "rgb(1e1e2e)", size = 13, icon = "",
  action = "hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = \"maximized\" })'",
})
hl.plugin.hyprbars.add_button({
  bg_color = "rgb(f9e2af)", fg_color = "rgb(1e1e2e)", size = 13, icon = "",
  action = "hyprctl dispatch 'hl.dsp.window.move({ workspace = \"special:ridotte\", follow = false })'",
})
