{ config, pkgs, lib, imp, ... }:

let
  c = imp.colori;
  pulsanti = {
    lock = "system-lock-screen";
    logout = "system-log-out";
    reboot = "system-reboot";
    shutdown = "system-shutdown";
  };
  # Icone del tema (Papirus) ricolorate e convertite in PNG: wlogout non
  # disegna le SVG né le icone del tema. Due per pulsante: colore del testo
  # e colore dell'accento (mouse sopra).
  icone = pkgs.runCommand "icone-menu" { nativeBuildInputs = [ pkgs.librsvg ]; } (
    lib.concatStrings (lib.mapAttrsToList (nome: icona: ''
      mkdir -p $out
      svg=$(find -L ${config.gtk.iconTheme.package}/share/icons -path '*symbolic/actions/${icona}-symbolic.svg' | head -1)
      sed 's/color:#444444/color:#${c.testo}/' "$svg" > testo.svg
      sed 's/color:#444444/color:#${c.accento}/' "$svg" > accento.svg
      rsvg-convert -w 96 -h 96 testo.svg -o $out/${nome}.png
      rsvg-convert -w 96 -h 96 accento.svg -o $out/${nome}-accento.png
    '') pulsanti)
  );
in

{
  # Menu di spegnimento a tutto schermo (pulsante ⏻ nella barra)
  programs.wlogout = {
    enable = true;
    layout = [
      { label = "lock"; action = "blocca"; text = "Blocca"; keybind = "l"; }
      { label = "logout"; action = "hyprctl dispatch 'hl.dsp.exit()'"; text = "Esci"; keybind = "e"; }
      { label = "reboot"; action = "systemctl reboot"; text = "Riavvia"; keybind = "r"; }
      { label = "shutdown"; action = "systemctl poweroff"; text = "Spegni"; keybind = "s"; }
    ];
    style = ''
      * {
        font-family: "${imp.font.mono}";
        background-image: none;
        box-shadow: none;
      }
      window { background-color: alpha(#${c.sfondoScuro}, 0.92); }
      button {
        margin: 12px;
        /* tutti larghi uguali, qualunque sia la lunghezza del nome */
        min-width: 150px;
        border: 1px solid #${c.bordo};
        border-radius: ${toString imp.aspetto.arrotondamento}px;
        background-color: #${c.sfondo};
        background-repeat: no-repeat;
        background-position: center 38%;
        background-size: 44px;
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
    ''
    + lib.concatStrings (lib.mapAttrsToList (nome: _: ''
      #${nome} { background-image: url("${icone}/${nome}.png"); }
      #${nome}:hover { background-image: url("${icone}/${nome}-accento.png"); }
    '') pulsanti);
  };
}
