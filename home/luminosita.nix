{ pkgs, imp, ... }:

# Luminosità dei monitor dalla barra: clic sull'icona 󰃠 per portarli tutti
# allo stesso livello (30, 60, 100% a giro), rotella per cambiarla di
# un passo (10%, impostazioni.nix) su tutti e due i monitor insieme (via DDC/CI, il cavo
# del monitor: ci mette circa un secondo).
# Se non funziona (col driver NVIDIA a volte DDC/CI non risponde), in
# modules/nvidia.nix aggiungere:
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
        +) valore=("+" ${toString imp.passoLuminosita}) ;;
        -) valore=("-" ${toString imp.passoLuminosita}) ;;
        # clic: tutti i monitor allo stesso livello, a giro 30 → 60 → 100
        giro)
          livello=$(cat "$run/luminosita.livello" 2>/dev/null || echo 100)
          case "$livello" in 30) livello=60 ;; 60) livello=100 ;; *) livello=30 ;; esac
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
    format = "󰃠";
    on-scroll-up = "luminosita +";
    on-scroll-down = "luminosita -";
    on-click = "luminosita giro";
    tooltip-format = "Luminosità dei monitor: rotella per cambiarla, clic per 30 / 60 / 100%";
  };
}
