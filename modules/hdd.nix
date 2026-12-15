{ imp, ... }:

# Parte ext4 dell'HDD da 2 TB (solo NixOS), montata all'avvio in
# /mnt/dati: giochi Steam (/mnt/dati/Giochi) e Docker (modules/sviluppo.nix).
# La parte NTFS è di Windows e resta nascosta (modules/windows.nix).
# L'etichetta è in impostazioni.nix (hdd).
# "nofail": se l'HDD manca il PC si avvia lo stesso, senza aspettarlo.
{
  fileSystems."/mnt/dati" = {
    device = "/dev/disk/by-label/${imp.hdd.dati}";
    fsType = "ext4";
    options = [ "nofail" ];
  };

  # Cartella dei giochi sulla parte Linux, di proprietà del tuo utente
  # (in Steam: Impostazioni → Archiviazione → aggiungi /mnt/dati/Giochi)
  systemd.services.cartelle-hdd = {
    description = "Cartelle dell'utente sull'HDD";
    wantedBy = [ "multi-user.target" ];
    unitConfig = {
      RequiresMountsFor = [ "/mnt/dati" ];
      ConditionPathIsMountPoint = "/mnt/dati";
    };
    serviceConfig.Type = "oneshot";
    script = ''
      mkdir -p /mnt/dati/Giochi
      chown ${imp.utente}:users /mnt/dati/Giochi
    '';
  };
}
