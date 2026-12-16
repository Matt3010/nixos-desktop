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
    runtimeInputs = with pkgs; [ ddcutil util-linux coreutils gnugrep gnused ];
    text = ''
      run="''${XDG_RUNTIME_DIR:-/tmp}"
      # un passo alla volta: gli scatti in più mentre lavora si ignorano
      exec 9>"$run/luminosita.blocco"
      flock -n 9 || exit 0
      # i monitor si cercano una volta sola (è lento)
      elenco="$run/luminosita.monitor"
      if [ ! -s "$elenco" ]; then
        ddcutil detect --brief 2>/dev/null | sed -n 's|^ *I2C bus: */dev/i2c-\([0-9]*\).*|\1|p' > "$elenco"
      fi
      case "''${1:-}" in
        +) segno="+" ;;
        -) segno="-" ;;
        *) echo "uso: luminosita + | -" >&2; exit 1 ;;
      esac
      while read -r bus; do
        ddcutil --bus "$bus" --noverify setvcp 10 "$segno" ${toString imp.passoLuminosita} &
      done < "$elenco"
      wait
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
