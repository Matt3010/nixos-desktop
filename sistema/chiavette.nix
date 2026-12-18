{ ... }:

# Monta da solo chiavette USB e altri dischi all'accesso (l'HDD si monta
# già all'avvio, sistema/hdd.nix):
# compaiono nel file manager e in /run/media/matteo/
{
  services.udiskie = {
    enable = true;
    automount = true;
    notify = true;
    tray = "never";
  };
}
