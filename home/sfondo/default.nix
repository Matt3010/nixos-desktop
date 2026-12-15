{ pkgs, lib, imp, ... }:

# Sfondo animato a puntini, senza immagini: si disegna da solo (glpaper +
# lo shader puntini.frag). Dieci temi astratti, o "casuale" che passa da
# uno all'altro. Si sceglie dalla ricerca (SUPER + Spazio → "Sfondo"):
# "Sfondo: Onde", "Sfondo: Casuale", "Sfondo: Grana"... La scelta resta salvata.
# Grandezza dei puntini, velocità, contrasto e durata dei temi:
# impostazioni.nix, sezione "sfondo". Lo stesso sfondo fa da salvaschermo
# (salvaschermo.nix) e da sfondo del login (modules/login.nix).
let
  sfondo = import ./comando.nix { inherit pkgs imp; };

  temi = [ "onde" "nuvole" "cerchi" "mappa" "plasma" "dune" "vortice" "aurora" "celle" "gocce" "casuale" ];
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
}
