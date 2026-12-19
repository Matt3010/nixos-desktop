{ pkgs, ... }:

# Giochi: GameMode.
{
  # Ottimizza CPU e GPU mentre giochi (si lancia il gioco con  gamemoderun <gioco>)
  programs.gamemode = {
    enable = true;
    # mentre giochi lo sfondo animato si ferma: la scheda video è tutta per il gioco
    settings.custom = {
      start = "${pkgs.procps}/bin/pkill -STOP -x glpaper";
      end = "${pkgs.procps}/bin/pkill -CONT -x glpaper";
    };
  };
}
