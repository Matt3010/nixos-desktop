{ config, lib, pkgs, ... }:

# Flatpak: app da Flathub, per i programmi che non sono tra i pacchetti.
# Si scelgono in app.nix (lista "flathub"): si installano da sole all'avvio
# e a ogni  applica , così dopo una reinstallazione tornano.
# Quelle installate a mano (GNOME Software o  flatpak install flathub <nome>)
# funzionano lo stesso, ma non sono salvate da nessuna parte.
{
  options.app.flathub = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "App da installare da Flathub (vedi app.nix)";
  };

  config = {
    services.flatpak.enable = true;

    # Aggiunge Flathub e installa le app della lista che mancano.
    # Non aspetta: il login parte subito, le app arrivano appena c'è la rete.
    systemd.services.flathub = {
      description = "Flathub e app scelte in app.nix";
      wantedBy = [ "multi-user.target" ];
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      path = [ pkgs.flatpak ];
      script = ''
        flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
        for app in ${lib.escapeShellArgs config.app.flathub}; do
          flatpak info "$app" >/dev/null 2>&1 \
            || flatpak install --system --noninteractive flathub "$app"
        done
      '';
      serviceConfig = {
        # "simple": il login non lo aspetta
        Type = "simple";
        # se all'avvio la rete non c'è ancora, riprova
        Restart = "on-failure";
        RestartSec = 30;
      };
    };

    # Negozio grafico
    environment.systemPackages = [ pkgs.gnome-software ];
  };
}
