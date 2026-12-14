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
  };
}
