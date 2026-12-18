{ pkgs, ... }:

# LED RGB sempre spenti: all'avvio e dopo ogni sospensione OpenRGB mette
# tutto a nero (RAM, dissipatore Corsair, scheda madre, scheda video,
# mouse). Quello che OpenRGB non riconosce resta com'è.
# Controllo: `sudo openrgb --noautoconnect --list-devices` elenca cosa vede.
{
  # bus i2c: servono a OpenRGB (RAM, scheda madre) e a ddcutil (luminosità
  # dei monitor, desktop/luminosita.nix)
  hardware.i2c.enable = true;
  boot.kernelModules = [ "i2c-piix4" ]; # il bus SMBus delle schede madri AMD
  services.udev.packages = [ pkgs.openrgb ];

  systemd.services.led-spenti = {
    description = "Spegne i LED RGB";
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      # "simple": il login non lo aspetta
      Type = "simple";
      # qualche secondo per far comparire i dispositivi USB
      ExecStartPre = "${pkgs.coreutils}/bin/sleep 5";
      ExecStart = "${pkgs.openrgb}/bin/openrgb --noautoconnect --mode direct --color 000000";
    };
  };
  # dopo la sospensione alcuni LED si riaccendono
  powerManagement.resumeCommands = "${pkgs.systemd}/bin/systemctl --no-block start led-spenti.service";
}
