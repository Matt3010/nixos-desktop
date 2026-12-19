{ pkgs, lib, imp, ... }:

# Sfondo animato a puntini (glpaper + lo shader puntini.frag; temi in
# temi.nix). Si sceglie dalla ricerca: "Sfondo: Onde", "Sfondo: Grana"...
let
  sfondo = import ./comando.nix { inherit pkgs imp; };

  temi = import ./temi.nix ++ [ "casuale" ];
  maiuscola = t: lib.toUpper (lib.substring 0 1 t) + lib.substring 1 (-1) t;
  voce = t: lib.nameValuePair "sfondo-${t}" {
    name = "Sfondo: ${maiuscola t}";
    exec = "sfondo ${t}";
    icon = "preferences-desktop-wallpaper";
    terminal = false;
  };
in
{
  home.packages = [ sfondo ];

  xdg.desktopEntries = lib.listToAttrs (map voce (temi ++ [ "grana" "ordinato" ]));

  # ogni minuto: se su un monitor lo sfondo non c'è o è rimasto nero, riparte
  # (sfondo controlla, in comando.nix). Cosa ha fatto: journalctl --user -u sfondo-controllo
  systemd.user.services.sfondo-controllo = {
    Unit.Description = "Fa ripartire lo sfondo se si è bloccato";
    Service = {
      Type = "oneshot";
      ExecStart = "${sfondo}/bin/sfondo controlla";
      TimeoutStartSec = 30; # se si blocca non tiene fermi gli altri comandi "sfondo"
    };
  };
  systemd.user.timers.sfondo-controllo = {
    Unit.Description = "Controlla lo sfondo ogni minuto";
    Timer = {
      OnActiveSec = "2min";
      OnUnitActiveSec = "1min";
      AccuracySec = "5s"; # di serie systemd lo farebbe ogni 1-2 minuti
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
