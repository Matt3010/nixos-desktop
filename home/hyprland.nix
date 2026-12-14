{ pkgs, lib, ... }:

let
  wallpaper = "${pkgs.nixos-artwork.wallpapers.catppuccin-mocha.src}";
in
{
  wayland.windowManager.hyprland = {
    enable = true;
    # Usa Hyprland e il portal installati da NixOS (modules/desktop.nix)
    package = null;
    portalPackage = null;

    # Da Hyprland 0.57 la configurazione si scrive in Lua (~/.config/hypr/hyprland.lua)
    configType = "lua";

    # Barre del titolo con i pulsanti
    plugins = [ pkgs.hyprlandPlugins.hyprbars ];

    extraConfig = ''
      ---------------------------------------------------------------
      -- Monitor: due Full HD affiancati in automatico.
      -- Per sceglierne posizione e risoluzione col mouse usa nwg-displays:
      -- salva ~/.config/hypr/monitors.lua, caricato qui sotto.
      ---------------------------------------------------------------
      hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
      pcall(require, "monitors")

      ---------------------------------------------------------------
      -- NVIDIA GTX 1060
      ---------------------------------------------------------------
      hl.env("LIBVA_DRIVER_NAME", "nvidia")
      hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
      hl.env("NVD_BACKEND", "direct")

      ---------------------------------------------------------------
      -- Avvio: sfondo e dock in alto
      ---------------------------------------------------------------
      hl.on("hyprland.start", function()
        hl.exec_cmd("swaybg -i ${wallpaper} -m fill")
        hl.exec_cmd("nwg-dock-hyprland -p top -i 28 -mt 8")
      end)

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
        cursor = { no_hardware_cursors = true },
        input = {
          kb_layout = "us",
          follow_mouse = 1,
        },
        plugin = {
          hyprbars = {
            bar_height = 26,
            bar_color = "rgba(1e1e2eee)",
            bar_text_font = "Inter",
            bar_text_size = 10,
            bar_padding = 12,
            bar_button_padding = 8,
            bar_part_of_window = true,
            bar_precedence_over_border = true,
            on_double_click = "hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = \"maximized\" })'",
          },
        },
      })

      hl.curve("dolce", { type = "bezier", points = { {0.25, 0.9}, {0.3, 1} } })
      hl.animation({ leaf = "windows",    enabled = true, speed = 4, bezier = "dolce", style = "popin 85%" })
      hl.animation({ leaf = "fade",       enabled = true, speed = 4, bezier = "dolce" })
      hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "dolce", style = "slide" })

      ---------------------------------------------------------------
      -- Pulsanti della barra del titolo (da destra): chiudi, ingrandisci, riduci
      -- Trascina la barra per spostare la finestra, doppio clic per ingrandirla
      ---------------------------------------------------------------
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

      ---------------------------------------------------------------
      -- Finestre di impostazioni sempre flottanti e centrate
      ---------------------------------------------------------------
      hl.window_rule({
        name = "impostazioni-flottanti",
        match = { class = "^(org.pulseaudio.pavucontrol|blueman-manager|nm-connection-editor|nwg-look|nwg-displays)$" },
        float = true,
        center = true,
      })

      ---------------------------------------------------------------
      -- Scorciatoie (facoltative: tutto si fa anche col mouse)
      ---------------------------------------------------------------
      local mod = "SUPER"
      hl.bind(mod .. " + RETURN", hl.dsp.exec_cmd("kitty"))
      hl.bind(mod .. " + SPACE",  hl.dsp.exec_cmd("nwg-drawer"))
      hl.bind(mod .. " + E",      hl.dsp.exec_cmd("nautilus"))
      hl.bind(mod .. " + Q",      hl.dsp.window.close())
      hl.bind(mod .. " + F",      hl.dsp.window.fullscreen())
      hl.bind(mod .. " + V",      hl.dsp.window.float({ action = "toggle" }))
      hl.bind(mod .. " + L",      hl.dsp.exec_cmd("loginctl lock-session"))
      hl.bind(mod .. " + M",      hl.dsp.workspace.toggle_special("ridotte"))
      hl.bind("Print",            hl.dsp.exec_cmd("grim -g \"$(slurp)\" - | wl-copy"))

      hl.bind(mod .. " + left",  hl.dsp.focus({ direction = "left" }))
      hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
      hl.bind(mod .. " + up",    hl.dsp.focus({ direction = "up" }))
      hl.bind(mod .. " + down",  hl.dsp.focus({ direction = "down" }))

      for i = 1, 9 do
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
    '';
  };

  # Stile del dock
  xdg.configFile."nwg-dock-hyprland/style.css".text = ''
    window {
      background: rgba(30, 30, 46, 0.85);
      border-radius: 16px;
      border: 1px solid rgba(137, 180, 250, 0.15);
    }
    #box { padding: 3px 6px; }
    button, image {
      background: none;
      border-style: none;
      box-shadow: none;
    }
    button {
      padding: 4px;
      margin: 0 2px;
      border-radius: 10px;
    }
    button:hover { background-color: rgba(205, 214, 244, 0.12); }
    #active { border-bottom: 2px solid #89b4fa; }
  '';

  # App fissate nel dock (poi le cambi col tasto destro: "Pin"/"Unpin")
  home.activation.dockPinned = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$HOME/.cache"
    if [ ! -f "$HOME/.cache/nwg-dock-pinned" ]; then
      printf '%s\n' kitty org.gnome.Nautilus google-chrome code phpstorm discord spotify steam > "$HOME/.cache/nwg-dock-pinned"
    fi
  '';
}
