{ pkgs, imp, ... }:

# Luce notturna sempre accesa: schermo più caldo, meno luce blu.
# Pulsante 󰖔 nella barra (grigio quando è spenta) per spegnerla al volo (es. per valutare i
# colori di un sito); al prossimo login torna accesa.
# L'intensità si cambia in impostazioni.nix (temperaturaLuceNotturna).
let
  temperatura = imp.temperaturaLuceNotturna;

  luceNotturna = pkgs.writeShellScriptBin "luce-notturna" ''
    spenta=$(hyprctl hyprsunset identity get 2>/dev/null)

    if [ "$1" = "stato" ]; then
      if [ "$spenta" = "true" ]; then c=spenta t=disattivata; else c=accesa t=attiva; fi
      printf '{"text": "󰖔", "class": "%s", "tooltip": "Luce notturna: %s"}\n' "$c" "$t"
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
