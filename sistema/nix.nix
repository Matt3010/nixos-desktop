{ config, imp, ... }:

# Nix, il gestore dei pacchetti: pulizia automatica e app non libere.
{
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
  };
  # una volta a settimana unisce i file doppi dello store (libera spazio
  # senza rallentare ogni rebuild)
  nix.optimise.automatic = true;

  # Pulizia settimanale: tiene le ultime versioni del sistema (quante: in
  # impostazioni.nix, aggiornamenti.versioni; servono per tornare indietro
  # dal menu di avvio) e cancella il resto che non serve più; poi rifà il
  # menu di avvio, così non mostra versioni cancellate
  nix.gc = {
    automatic = true;
    dates = "weekly";
  };
  systemd.services.nix-gc.serviceConfig = {
    ExecStartPre = "${config.nix.package}/bin/nix-env -p /nix/var/nix/profiles/system --delete-generations +${toString imp.aggiornamenti.versioni}";
    ExecStartPost = "/nix/var/nix/profiles/system/bin/switch-to-configuration boot";
  };

  # App non libere (Chrome, Steam, Discord, Spotify, driver NVIDIA...)
  nixpkgs.config.allowUnfree = true;
}
