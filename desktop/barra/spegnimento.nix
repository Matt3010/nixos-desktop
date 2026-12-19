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
    # Pulsanti compatti al centro: icona sopra e nome sotto, centrati,
    # monospace. Si evidenzia solo quello sotto il mouse; Esc chiude.
    # Le icone sono quelle "symbolic" del tema (Papirus): GTK le colora
    # col colore del testo, così diventano dell'accento insieme al nome
    style = ''
      * {
        font-family: "${imp.font.mono}";
        background-image: none;
        box-shadow: none;
      }
      button {
        background-repeat: no-repeat;
        background-position: center 38%;
        background-size: 44px;
      }
      #lock { background-image: -gtk-icontheme("system-lock-screen-symbolic"); }
      #logout { background-image: -gtk-icontheme("system-log-out-symbolic"); }
      #reboot { background-image: -gtk-icontheme("system-reboot-symbolic"); }
      #shutdown { background-image: -gtk-icontheme("system-shutdown-symbolic"); }
      window { background-color: alpha(#${c.sfondoScuro}, 0.92); }
      button {
        margin: 12px;
        border: 1px solid #${c.bordo};
        border-radius: ${toString imp.aspetto.arrotondamento}px;
        background-color: #${c.sfondo};
        color: #${c.testo};
        font-size: 18px;
      }
      /* evidenziato solo quello sotto il mouse */
      button:focus { border-color: #${c.bordo}; color: #${c.testo}; }
      button:hover {
        border-color: #${c.accento};
        color: #${c.accento};
        background-color: #${c.sfondo};
      }
    '';
  };
}
