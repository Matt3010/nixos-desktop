{ pkgs, imp, ... }:

# Luminosità dei monitor dalla barra (icona 󰖨: clic e rotella), via DDC/CI,
# il cavo del monitor: ci mette circa un secondo.
# Se non funziona (col driver NVIDIA a volte DDC/CI non risponde), in
# sistema/scheda-video.nix aggiungere:
#   boot.extraModprobeConfig = "options nvidia NVreg_RegistryDwords=RMUseSwI2c=0x01;RMI2cSpeed=100";
# Prova a mano:  ddcutil detect
let
  luminosita = pkgs.writeShellApplication {
    name = "luminosita";
    runtimeInputs = with pkgs; [ ddcutil util-linux coreutils gawk ];
    text = ''
      run="''${XDG_RUNTIME_DIR:-/tmp}"
      # un passo alla volta: gli scatti in più mentre lavora si ignorano
      exec 9>"$run/luminosita.blocco"
      flock -n 9 || exit 0
      # i monitor si cercano una volta sola (è lento); solo quelli veri
      # ("Display N"), non quelli finti o spenti
      elenco="$run/luminosita.monitor"
      if [ ! -s "$elenco" ]; then
        ddcutil detect --brief 2>/dev/null | awk '
          /^Display/ { d = 1; next }
          /^[^ ]/ { d = 0 }
          d && /I2C bus:/ { sub(/.*\/dev\/i2c-/, ""); print $1 }' > "$elenco"
      fi
      case "''${1:-}" in
        # rotella: si parte dal primo monitor e si portano tutti allo stesso
        # valore, così restano uguali anche se prima non lo erano
        +|-)
          # il livello salvato (veloce); se non c'è, quello del monitor. Se il
          # monitor non risponde la prossima volta si ricercano i monitor
          ora=$(cat "$run/luminosita.livello" 2>/dev/null \
            || ddcutil --bus "$(head -1 "$elenco")" getvcp 10 --brief 2>/dev/null | awk '{print $4}' || true)
          case "$ora" in "" | *[!0-9]*) rm -f "$elenco"; ora=100 ;; esac
          if [ "$1" = + ]; then ora=$((ora + ${toString imp.passoLuminosita})); else ora=$((ora - ${toString imp.passoLuminosita})); fi
          [ "$ora" -gt 100 ] && ora=100
          [ "$ora" -lt 0 ] && ora=0
          echo "$ora" > "$run/luminosita.livello"
          valore=("$ora") ;;
        # clic: tutti i monitor allo stesso livello, a giro 30 → 60 → 100
        # (dopo un riavvio il livello salvato non c'è: si legge quello del
        # monitor, così il primo clic cambia davvero qualcosa)
        giro)
          livello=$(cat "$run/luminosita.livello" 2>/dev/null \
            || ddcutil --bus "$(head -1 "$elenco")" getvcp 10 --brief 2>/dev/null | awk '{print $4}' || true)
          case "$livello" in "" | *[!0-9]*) livello=100 ;; esac
          # il primo dei tre più alto di quello di ora; dopo il 100 si torna al 30
          if [ "$livello" -lt 30 ]; then livello=30
          elif [ "$livello" -lt 60 ]; then livello=60
          elif [ "$livello" -lt 100 ]; then livello=100
          else livello=30; fi
          echo "$livello" > "$run/luminosita.livello"
          valore=("$livello") ;;
        *) echo "uso: luminosita + | - | giro" >&2; exit 1 ;;
      esac
      while read -r bus; do
        ddcutil --bus "$bus" --noverify setvcp 10 "''${valore[@]}" &
      done < "$elenco"
      # se un monitor non ha risposto (spento, scollegato) la prossima
      # volta si ricercano
      ok=1
      for p in $(jobs -p); do wait "$p" || ok=0; done
      [ "$ok" = 1 ] || rm -f "$elenco"
    '';
  };
in
{
  home.packages = [ luminosita pkgs.ddcutil ];

  programs.waybar.settings.mainBar."custom/luminosita" = {
    format = "󰖨";
    on-scroll-up = "luminosita +";
    on-scroll-down = "luminosita -";
    on-click = "luminosita giro";
    tooltip-format = "Luminosità";
  };
}
