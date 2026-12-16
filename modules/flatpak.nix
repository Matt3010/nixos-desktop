{ pkgs, ... }:

# Flatpak: app installate a mano da Flathub, per i programmi che non sono
# in nixpkgs e non esistono come AppImage.
# Si installano da GNOME Software (SUPER + Spazio → "Software") oppure
# da terminale:  flatpak install flathub <nome>
# Restano installate a ogni rebuild; non sono salvate nel repository.
{
  services.flatpak.enable = true;

  # Aggiunge Flathub al primo avvio (una volta sola)
  systemd.services.flathub = {
    description = "Aggiunge il repository Flathub";
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    path = [ pkgs.flatpak ];
    script = ''
      flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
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
}
