{ imp, ... }:

# ===================================================================
#  IL SISTEMA: quello che non si vede, ma fa funzionare il PC
# ===================================================================
#  Un file per ogni parte; il nome dice cosa fa.
#
#    avvio.nix       menu di avvio (NixOS / Windows)
#    rete.nix  lingua.nix  utente.nix
#    nix.nix         pulizia automatica e versioni precedenti
#    aggiornamenti.nix  "Aggiorna il sistema" e promemoria
#    comandi.nix     i comandi  applica  e  cerca-app
#    nvidia.nix  cpu.nix  memoria.nix  priorita.nix   hardware e prestazioni
#    audio.nix  bluetooth.nix  mouse.nix  led.nix
#    hdd.nix         il disco dati (/mnt/dati) e le sue cartelle
#    cartelle.nix    le cartelle della home (posti: impostazioni.nix)
#    chiavette.nix   chiavette USB e dischi esterni
#    windows.nix     dischi di Windows
#    salute-dischi.nix  avviso se un disco si sta rompendo
#    portachiavi.nix  password salvate
#    flatpak.nix  appimage.nix   app da fuori (la lista è in app.nix)
#    giochi.nix      GameMode (Steam è in app.nix)
# ===================================================================
{
  # parte di sistema
  imports = [
    ./avvio.nix
    ./rete.nix
    ./lingua.nix
    ./utente.nix
    ./nix.nix
    ./nvidia.nix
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
    ./giochi.nix
  ];

  # parte del tuo utente
  home-manager.users.${imp.utente}.imports = [
    ./aggiornamenti.nix
    ./comandi.nix
    ./cartelle.nix
    ./chiavette.nix
  ];
}
