{ pkgs, ... }:

# Statistiche nella barra, a sinistra dopo i workspace: un solo blocco
# "cpu 3%  ram 7%". Passandoci sopra col mouse: CPU, temperature di CPU e
# GPU e RAM. Le temperature compaiono nella barra solo quando sono
# critiche (CPU da 90 °C, GPU da 85 °C), in rosso; CPU o RAM sopra il 90%
# in giallo. Il disco si vede in btop.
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

      # RAM
      read -r ram usata totale < <(awk '/^MemTotal/ { t = $2 } /^MemAvailable/ { a = $2 }
        END { printf "%d %.1f %.1f\n", 100 * (t - a) / t, (t - a) / 1048576, t / 1048576 }' /proc/meminfo)

      # temperature dai sensori: CPU (k10temp sui Ryzen, coretemp sugli
      # Intel) e scheda video AMD (amdgpu); NVIDIA con nvidia-smi
      tcpu="" tgpu=""
      for h in /sys/class/hwmon/hwmon*; do
        case "$(cat "$h/name" 2>/dev/null)" in
          k10temp|coretemp) [ -n "$tcpu" ] || tcpu=$(( $(cat "$h/temp1_input") / 1000 )) ;;
          amdgpu) [ -n "$tgpu" ] || tgpu=$(( $(cat "$h/temp1_input") / 1000 )) ;;
        esac
      done
      if [ -z "$tgpu" ] && [ -x /run/current-system/sw/bin/nvidia-smi ]; then
        tgpu=$(/run/current-system/sw/bin/nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits 2>/dev/null | head -n1 || true)
      fi

      testo="cpu $uso%  ram $ram%"
      classe=""
      if [ "$uso" -ge 90 ] || [ "$ram" -ge 90 ]; then classe="warning"; fi
      if [ -n "$tcpu" ] && [ "$tcpu" -ge 90 ]; then testo="$testo  cpu $tcpu°"; classe="critical"; fi
      if [ -n "$tgpu" ] && [ "$tgpu" -ge 85 ]; then testo="$testo  gpu $tgpu°"; classe="critical"; fi

      jq -cn --arg testo "$testo" --arg classe "$classe" \
        --arg tip "Processore: $uso% · ''${tcpu:-–} °C
      Scheda video: ''${tgpu:-–} °C
      Memoria: $usata GB di $totale GB" \
        '{text: $testo, class: $classe, tooltip: ($tip | gsub("\n +"; "\n"))}'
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
      on-click = "apri kitty -e btop";
    };
  };
}
