{ imp, ... }:

# Parte ext4 dell'HDD da 2 TB (solo NixOS), montata all'avvio in
# /mnt/dati (impostazioni.nix, hdd.cartella): giochi Steam (Giochi), Docker
# (docker, modules/sviluppo.nix), download (Scaricati, home/cartelle.nix) ed
# emulatori Android (Android/avd, ambienti.nix): le cose grandi, non sull'SSD.
# La parte NTFS è di Windows e resta nascosta (modules/windows.nix).
# L'etichetta è in impostazioni.nix (hdd).
# "nofail": se l'HDD manca il PC si avvia lo stesso, senza aspettarlo.
let
  hdd = imp.hdd.cartella;
in
{
  fileSystems.${hdd} = {
    device = "/dev/disk/by-label/${imp.hdd.dati}";
    fsType = "ext4";
    options = [ "nofail" ];
  };

  # Cartelle sulla parte Linux, di proprietà del tuo utente
  # (in Steam: Impostazioni → Archiviazione → aggiungi /mnt/dati/Giochi)
  systemd.services.cartelle-hdd = {
    description = "Cartelle dell'utente sull'HDD";
    wantedBy = [ "multi-user.target" ];
    unitConfig = {
      RequiresMountsFor = [ hdd ];
      ConditionPathIsMountPoint = hdd;
    };
    serviceConfig.Type = "oneshot";
    script = ''
      for d in Giochi Scaricati Android Android/avd; do
        mkdir -p "${hdd}/$d"
        chown ${imp.utente}:users "${hdd}/$d"
      done
    '';
  };
}
