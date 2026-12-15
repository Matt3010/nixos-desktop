{ pkgs, ... }:

# Statistiche nella barra, a sinistra dopo i workspace:
# CPU, RAM, temperatura CPU (AMD, sensore k10temp), temperatura GPU
# (NVIDIA) e spazio libero del disco di sistema.
# Gialle sopra 70 (% o °C), rosse sopra 90 (85 °C per la GPU).
# Clic: apre btop.
let
  # Temperatura della GTX 1060 letta con nvidia-smi (installato col driver)
  tempGpu = pkgs.writeShellApplication {
    name = "temp-gpu";
    text = ''
      t=$(/run/current-system/sw/bin/nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits 2>/dev/null | head -n1 || true)
      if [ -z "$t" ]; then
        echo '{"text": "󰢮 --", "tooltip": "GPU non leggibile"}'
        exit 0
      fi
      stato=""
      if [ "$t" -ge 85 ]; then stato="critical"; elif [ "$t" -ge 70 ]; then stato="warning"; fi
      printf '{"text": "󰢮 %s°", "class": "%s", "tooltip": "GPU %s °C"}\n' "$t" "$stato" "$t"
    '';
  };
in
{
  home.packages = [ tempGpu ];

  programs.waybar.settings.mainBar = {
    "custom/separatore" = {
      format = "│";
      tooltip = false;
    };

    cpu = {
      interval = 3;
      format = " {usage}%";
      states = { warning = 70; critical = 90; };
      on-click = "hyprctl dispatch 'hl.dsp.exec_cmd(\"kitty -e btop\")'";
      tooltip-format = "CPU {usage}%";
    };

    memory = {
      interval = 3;
      format = "󰍛 {percentage}%";
      states = { warning = 70; critical = 90; };
      on-click = "hyprctl dispatch 'hl.dsp.exec_cmd(\"kitty -e btop\")'";
      tooltip-format = "RAM {used:0.1f} / {total:0.1f} GB";
    };

    temperature = {
      interval = 3;
      # Ryzen 7 5800X: sensore k10temp, valore Tctl (= temperatura reale).
      # Sotto carico arriva normalmente a 85-90 °C, quindi rosso da 90.
      hwmon-path-abs = "/sys/devices/pci0000:00/0000:00:18.3/hwmon";
      input-filename = "temp1_input";
      critical-threshold = 90;
      format = " {temperatureC}°";
      format-critical = " {temperatureC}°";
      on-click = "hyprctl dispatch 'hl.dsp.exec_cmd(\"kitty -e btop\")'";
      tooltip-format = "CPU {temperatureC} °C";
    };

    "custom/temp-gpu" = {
      exec = "temp-gpu";
      return-type = "json";
      interval = 5;
      on-click = "hyprctl dispatch 'hl.dsp.exec_cmd(\"kitty -e btop\")'";
    };

    disk = {
      interval = 60;
      path = "/";
      format = "󰋊 {percentage_free}%";
      states = { warning = 80; critical = 90; };
      tooltip-format = "Disco: {free} liberi su {total}";
      on-click = "hyprctl dispatch 'hl.dsp.exec_cmd(\"kitty -e btop\")'";
    };
  };
}
