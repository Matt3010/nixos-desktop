{ config, imp, ... }:

# HDD da 2 TB, montato all'avvio sempre negli stessi punti:
#   /mnt/dati       parte ext4, solo NixOS: giochi Steam (/mnt/dati/Giochi)
#                   e Docker (modules/sviluppo.nix)
#   /mnt/condiviso  parte NTFS, condivisa con Windows (è il disco A:);
#                   la cartella Condivisa è anche in ~/Condivisa
# Le etichette delle partizioni sono in impostazioni.nix (hdd).
# "nofail": se l'HDD manca il PC si avvia lo stesso, senza aspettarlo.
let
  opzioni = [ "nofail" ];
  utente = config.users.users.${imp.utente};
in
{
  fileSystems."/mnt/dati" = {
    device = "/dev/disk/by-label/${imp.hdd.dati}";
    fsType = "ext4";
    options = opzioni;
  };

  fileSystems."/mnt/condiviso" = {
    device = "/dev/disk/by-label/${imp.hdd.condiviso}";
    fsType = "ntfs3";
    # file del tuo utente; nomi vietati da Windows rifiutati
    options = opzioni ++ [ "uid=${toString utente.uid}" "gid=100" "umask=022" "windows_names" ];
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
