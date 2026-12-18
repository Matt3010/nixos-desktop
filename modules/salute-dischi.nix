{ pkgs, imp, ... }:

# Salute dei dischi (smartd): legge i dati SMART di SSD e HDD (settori
# danneggiati, errori, temperatura) e fa da solo i test:
#   breve   ogni giorno alle 13
#   lungo   ogni sabato alle 14 (sull'HDD dura qualche ora, in background)
# Se un disco peggiora compare una notifica in alto a destra.
# Per guardare i dati a mano:  sudo smartctl -a /dev/sda
let
  notifica = pkgs.writeShellScript "notifica-disco" ''
    uid=$(${pkgs.coreutils}/bin/id -u ${imp.utente})
    ${pkgs.util-linux}/bin/runuser -u ${imp.utente} -- \
      ${pkgs.coreutils}/bin/env DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$uid/bus" \
      ${pkgs.libnotify}/bin/notify-send -u critical -a "Salute dei dischi" \
        "Possibile guasto del disco $SMARTD_DEVICESTRING" "$SMARTD_MESSAGE"
  '';
in
{
  environment.systemPackages = [ pkgs.smartmontools ]; # smartctl

  services.smartd = {
    enable = true;
    autodetect = true;
    # le notifiche già pronte (wall, X11, mail) non arrivano su Hyprland:
    # si usa la notifica qui sopra
    notifications = {
      wall.enable = false;
      x11.enable = false;
      mail.enable = false;
    };
    # -a tutti i controlli · -n standby,24,q non sveglia l'HDD fermo
    # (ma dopo 24 controlli saltati lo controlla comunque)
    # -s orari dei test · -W avvisa sopra i 50 °C e a 60 °C
    defaults.autodetected =
      "-a -o on -S on -n standby,24,q -s (S/../.././13|L/../../6/14) -W 4,50,60 -m <nomailer> -M exec ${notifica}";
    # ricorda quando ha fatto i test: quelli saltati a PC spento li fa
    # alla prima accensione
    extraOptions = [ "--savestates=/var/lib/smartd/" ];
  };
  systemd.services.smartd.serviceConfig.StateDirectory = "smartd";
}
