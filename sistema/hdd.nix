{ lib, imp, ... }:

# Parte ext4 dell'HDD da 2 TB (solo NixOS), montata all'avvio in
# /mnt/dati (impostazioni.nix, hdd.cartella): giochi Steam (Giochi), Docker
# (docker, sviluppo/docker.nix), download (Scaricati, sistema/cartelle.nix) ed
# emulatori Android (Android/avd, ambienti.nix): le cose grandi, non sull'SSD.
# La parte NTFS è di Windows e resta nascosta (sistema/windows.nix).
# L'etichetta è in impostazioni.nix (hdd).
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

  # Cartelle sulla parte Linux, di proprietà del tuo utente
  # (dove: impostazioni.nix, posti; in Steam la libreria va scelta una volta,
  # Impostazioni → Archiviazione → aggiungi la cartella dei giochi)
  systemd.services.cartelle-hdd = {
    description = "Cartelle dell'utente sull'HDD";
    wantedBy = [ "multi-user.target" ];
    unitConfig = {
      RequiresMountsFor = [ hdd ];
      ConditionPathIsMountPoint = hdd;
    };
    serviceConfig.Type = "oneshot";
    script = ''
      for d in "${p.giochi}" "${p.scaricati}" "${p.android}" "${p.android}/avd"; do
        mkdir -p "$d"
        chown ${imp.utente}:users "$d"
      done
    '';
  };
}
