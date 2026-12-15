{ imp, ... }:

let
  c = imp.colori;
in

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
    # Pulsanti di solo testo, monospace
    style = ''
      * {
        font-family: "${imp.font.mono}";
        background-image: none;
        box-shadow: none;
      }
      window { background-color: alpha(#${c.sfondoScuro}, 0.92); }
      button {
        margin: 12px;
        border: 1px solid #${c.bordo};
        border-radius: ${toString imp.aspetto.arrotondamento}px;
        background-color: #${c.sfondo};
        color: #${c.testo};
        font-size: 22px;
      }
      button:hover,
      button:focus {
        border-color: #${c.accento};
        color: #${c.accento};
        background-color: #${c.sfondo};
      }
    '';
  };
}
