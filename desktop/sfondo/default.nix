{ pkgs, lib, imp, ... }:

# Sfondo animato a puntini, senza immagini: si disegna da solo (glpaper +
# lo shader puntini.frag). Sedici temi astratti (elenco in temi.nix), o "casuale" che passa da
# uno all'altro. Si sceglie dalla ricerca (SUPER + Spazio → "Sfondo"):
# "Sfondo: Onde", "Sfondo: Casuale", "Sfondo: Grana"... La scelta resta salvata.
# Grandezza dei puntini, velocità, contrasto e durata dei temi:
# impostazioni.nix, sezione "sfondo". Lo stesso sfondo fa da salvaschermo
# (salvaschermo.nix) e da sfondo del login (desktop/login.nix).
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
