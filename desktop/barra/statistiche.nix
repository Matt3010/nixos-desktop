{ pkgs, ... }:

# Statistiche nella barra ("cpu 3%  ram 7%"), in giallo sopra il 90%.
# Clic: apre btop con tutti i dettagli.
let
  sistema = pkgs.writeShellApplication {
    name = "statistiche";
    runtimeInputs = with pkgs; [ coreutils gawk jq ];
    text = ''
      # CPU: uso nell'ultimo secondo, da /proc/stat
      cpu() { awk '/^cpu / { print $2+$3+$4+$5+$6+$7+$8+$9, $5+$6 }' /proc/stat; }
      read -r t1 i1 < <(cpu); sleep 1; read -r t2 i2 < <(cpu)
      uso=$(( t2 > t1 ? 100 * ((t2 - t1) - (i2 - i1)) / (t2 - t1) : 0 ))
      ram=$(awk '/^MemTotal/ { t = $2 } /^MemAvailable/ { a = $2 } END { printf "%d", 100 * (t - a) / t }' /proc/meminfo)

      classe=""
      if [ "$uso" -ge 90 ] || [ "$ram" -ge 90 ]; then classe="warning"; fi
      jq -cn --arg testo "cpu $uso%  ram $ram%" --arg classe "$classe" '{text: $testo, class: $classe}'
    '';
  };
in
{
  home.packages = [ sistema ];

  programs.waybar.settings.mainBar = {
    "custom/separatore" = {
      format = "│";
      tooltip = false;
    };

    "custom/statistiche" = {
      exec = "statistiche";
      return-type = "json";
      interval = 3;
      tooltip = false;
      on-click = "apri kitty -e btop";
    };
  };
}
