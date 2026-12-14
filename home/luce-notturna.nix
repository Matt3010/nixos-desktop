{ pkgs, ... }:

# Luce notturna sempre accesa: schermo più caldo, meno luce blu.
# Pulsante 󰖔/󰖨 nella barra per spegnerla al volo (es. per valutare i
# colori di un sito); al prossimo login torna accesa.
# Per cambiare l'intensità modifica "temperature": più basso = più caldo
# (6500 = neutro, 4500 = caldo, 3500 = molto caldo).
let
  temperatura = 4500;

  luceNotturna = pkgs.writeShellScriptBin "luce-notturna" ''
    spenta=$(hyprctl hyprsunset identity get 2>/dev/null)

    if [ "$1" = "stato" ]; then
      if [ "$spenta" = "true" ]; then echo "󰖨"; else echo "󰖔"; fi
      exit 0
    fi

    if [ "$spenta" = "true" ]; then
      hyprctl hyprsunset temperature ${toString temperatura}
    else
      hyprctl hyprsunset identity
    fi

    # aggiorna l'icona nella barra
    pkill -RTMIN+9 waybar || true
  '';
in
{
  home.packages = [ luceNotturna ];

  services.hyprsunset = {
    enable = true;
    settings.profile = [
      {
        time = "00:00";
        temperature = temperatura;
      }
    ];
  };
}
