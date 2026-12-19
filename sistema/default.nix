{ imp, ... }:

# Il sistema: quello che non si vede, ma fa funzionare il PC.
# Un file per ogni parte; il nome dice cosa fa.
{
  # parte di sistema
  imports = [
    ./avvio.nix
    ./rete.nix
    ./lingua.nix
    ./utente.nix
    ./nix.nix
    ./scheda-video.nix
    ./cpu.nix
    ./memoria.nix
    ./priorita.nix
    ./audio.nix
    ./bluetooth.nix
    ./mouse.nix
    ./led.nix
    ./hdd.nix
    ./windows.nix
    ./salute-dischi.nix
    ./portachiavi.nix
    ./flatpak.nix
    ./appimage.nix
  ];

  # parte del tuo utente
  home-manager.users.${imp.utente}.imports = [
    ./aggiornamenti.nix
    ./comandi.nix
    ./cartelle.nix
    ./chiavette.nix
  ];
}
