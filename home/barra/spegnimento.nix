{ ... }:

{
  # Menu di spegnimento a tutto schermo (pulsante ⏻ nella barra)
  programs.wlogout = {
    enable = true;
    layout = [
      { label = "lock"; action = "loginctl lock-session"; text = "Blocca"; keybind = "l"; }
      { label = "logout"; action = "hyprctl dispatch 'hl.dsp.exit()'"; text = "Esci"; keybind = "e"; }
      { label = "reboot"; action = "systemctl reboot"; text = "Riavvia"; keybind = "r"; }
      { label = "shutdown"; action = "systemctl poweroff"; text = "Spegni"; keybind = "s"; }
    ];
    # Pulsanti di solo testo, squadrati e monospace
    style = ''
      * {
        font-family: "JetBrainsMono Nerd Font";
        background-image: none;
        box-shadow: none;
      }
      window { background-color: rgba(17, 17, 27, 0.92); }
      button {
        margin: 12px;
        border: 1px solid #45475a;
        border-radius: 0;
        background-color: #1e1e2e;
        color: #cdd6f4;
        font-size: 22px;
      }
      button:hover,
      button:focus {
        border-color: #89b4fa;
        color: #89b4fa;
        background-color: #1e1e2e;
      }
    '';
  };
}
