{ pkgs, ... }:

# Giochi: GameMode (Steam si installa in app.nix).
{
  # Ottimizza CPU e GPU mentre giochi (opzione di lancio Steam: gamemoderun %command%)
  programs.gamemode = {
    enable = true;
    # mentre giochi lo sfondo animato si ferma: la scheda video è tutta per il gioco
    settings.custom = {
      start = "${pkgs.procps}/bin/pkill -STOP -x glpaper";
      end = "${pkgs.procps}/bin/pkill -CONT -x glpaper";
    };
  };
}
