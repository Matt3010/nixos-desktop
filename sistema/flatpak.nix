{ config, lib, pkgs, ... }:

# Flatpak: le app della lista "flathub" di app.nix si installano da sole
# all'avvio e a ogni  applica , così dopo una reinstallazione tornano.
# Quelle installate a mano funzionano lo stesso, ma non sono salvate.
{
  options.app.flathub = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "App da installare da Flathub (vedi app.nix)";
  };

  config = {
    services.flatpak.enable = true;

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

    environment.systemPackages = [ pkgs.gnome-software ];
  };
}
