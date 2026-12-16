{ pkgs, imp, ... }:

# Luminosità dei monitor dalla barra: rotella del mouse sull'icona 󰃠,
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
        +) segno="+" ;;
        -) segno="-" ;;
        *) echo "uso: luminosita + | -" >&2; exit 1 ;;
      esac
      while read -r bus; do
        ddcutil --bus "$bus" --noverify setvcp 10 "$segno" ${toString imp.passoLuminosita} &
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
    tooltip-format = "Luminosità dei monitor: usa la rotella";
  };
}
