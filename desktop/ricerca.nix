{ imp, lib, ... }:

# Barra di ricerca stile Spotlight (Vicinae): SUPER + Spazio
# App, calcolatrice, file, emoji, comandi di sistema.
# Gira in background per aprirsi all'istante; le sue impostazioni
# si possono cambiare anche dalla sua finestra (restano salvate).
# Colori, font e arrotondamento vengono da impostazioni.nix / colori.nix.
let
  c = imp.colori;
in
{
  programs.vicinae = {
    enable = true;
    systemd.enable = true;
    mutableSettings = true;

    # Tema generato dalla palette del desktop
    themes.desktop = {
      meta = {
        version = 1;
        name = "Desktop";
        description = "Palette di colori.nix";
        variant = "dark";
      };
      colors = {
        core = {
          background = "#${c.sfondo}";
          foreground = "#${c.testo}";
          secondary_background = "#${c.sfondoScuro}";
          border = "#${c.bordo}";
          accent = "#${c.accento}";
        };
        # icone dei comandi tutte grigie, come il resto del desktop
        accents = lib.genAttrs
          [ "blue" "green" "magenta" "orange" "purple" "red" "yellow" "cyan" ]
          (_: "#${c.spento}");
        list.item.selection = {
          background = "#${c.superficie}";
          secondary_background = "#${c.superficie}";
        };
        grid.item.background = "#${c.superficie}";
      };
    };

    settings = {
      font.normal.family = imp.font.mono;
      launcher_window = {
        rounding = imp.aspetto.arrotondamento;
        # finestra piena: di serie è semitrasparente e dietro si legge il
        # testo delle altre finestre
        opacity = 1.0;
        material = "none";
        # clic fuori dalla ricerca: si chiude (serve che possa perdere il
        # focus: di serie tiene la tastiera tutta per sé)
        layer_shell.keyboard_interactivity = "on_demand";
      };
      close_on_focus_loss = true;
      tray.enabled = false; # niente icona nel tray: si apre dalla lente nella barra
      # Niente comandi che con un Invio di troppo spengono il PC o
      # cancellano qualcosa: spegnere e riavviare si fa dal pulsante ⏻
      # nella barra. Restano Blocca e Sospendi.
      providers = {
        power.entrypoints = lib.genAttrs [ "power-off" "reboot" "soft-reboot" "logout" "hibernate" ]
          (_: { enabled = false; });
        clipboard.entrypoints = lib.genAttrs [ "clear" "clear-history" ] (_: { enabled = false; });
        browser-extension.entrypoints.clear-history.enabled = false;
      };
      theme = {
        dark.name = "desktop";
        light.name = "desktop";
      };
    };
  };
}
