{ lib, imp, ... }:

# La partizione dati dell'HDD (impostazioni.nix, hdd), montata all'avvio:
# le cose grandi, non sull'SSD (impostazioni.nix, posti).
# "nofail": se l'HDD manca il PC si avvia lo stesso, senza aspettarlo.
let
  hdd = imp.hdd.cartella;
  p = imp.posti;
in
{
  fileSystems.${hdd} = {
    # vale questa anche se pc/hardware-configuration.nix, rigenerato, ha
    # la stessa cartella
    device = lib.mkForce "/dev/disk/by-label/${imp.hdd.dati}";
    fsType = "ext4";
    options = [ "nofail" ];
  };

  # Un altro disco, sempre aperto in una cartella: togli i # davanti alle
  # righe qui sotto e cambia etichetta (data con GParted) e cartella.
  # fileSystems."/mnt/archivio" = {
  #   device = "/dev/disk/by-label/archivio";
  #   fsType = "ext4";
  #   options = [ "nofail" ];
  # };

  # Cartelle sull'HDD, di proprietà del tuo utente
  systemd.services.cartelle-hdd = {
    description = "Cartelle dell'utente sull'HDD";
    wantedBy = [ "multi-user.target" ];
    unitConfig = {
      RequiresMountsFor = [ hdd ];
      ConditionPathIsMountPoint = hdd;
    };
    serviceConfig.Type = "oneshot";
    script = ''
      for d in "${p.scaricati}" "${p.android}" "${p.android}/avd"; do
        mkdir -p "$d"
        chown ${imp.utente}:users "$d"
      done
    '';
  };
}
