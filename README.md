# nixos-desktop

Configurazione NixOS + Hyprland del PC fisso di Matteo: GTX 1060, due monitor Full HD, tastiera US, dual boot con Windows. Desktop minimale in stile terminale e usabile col mouse, con dock in alto e uno sfondo animato a puntini che fa anche da salvaschermo e da sfondo del login.

## Cosa c'è

| Parte | Programma |
| --- | --- |
| Desktop | Hyprland 0.57 (configurazione in Lua) |
| Barra in alto | Waybar: app, workspace, finestre ridotte, statistiche (CPU, RAM, temperature CPU e GPU, disco), icone, volume, orologio, spegnimento |
| Dock in alto | Simboli a caratteri al centro della barra: grigio chiusa, chiaro aperta, col colore d'accento attiva; si aggiorna solo quando cambiano le finestre |
| Ricerca stile Spotlight | Vicinae con SUPER + Spazio: app, calcolatrice, file, emoji |
| Barre del titolo | hyprbars: riduci, ingrandisci, chiudi; trascina per spostare |
| Login | ReGreet dentro un piccolo Hyprland, con lo sfondo animato a puntini |
| Portachiavi | gnome-keyring, sbloccato al login; usato da Chrome e VS Code |
| Luce notturna | Sempre accesa (hyprsunset, 4500 K), pulsante nella barra per spegnerla |
| Salvaschermo | Dopo 5 minuti barra e finestre spariscono e resta lo sfondo animato; blocco dopo 10, monitor spenti dopo 15; niente salvaschermo con un video o un gioco a schermo intero |
| Blocco schermo | hyprlock con orologio, sopra l'ultimo fotogramma dello sfondo |
| Sfondo | Animato a puntini, senza immagini (glpaper): 16 temi astratti o "casuale" che passa da uno all'altro; si ferma dove le finestre lo coprono, mentre giochi, a schermo bloccato o spento |
| Tema | Stile terminale: palette Monocromo (o Catppuccin), angoli di 6 px e font JetBrains Mono ovunque, adw-gtk3 scuro, icone Papirus, cursore Bibata |
| Avvio | GRUB con NixOS e Windows |
| Processore | Ryzen 7 5800X con amd-pstate e profili Bilanciato / Prestazioni / Risparmio; priorità automatica ai programmi (ananicy-cpp) |
| Scheda video | Driver NVIDIA 580 legacy (ultimo per la serie GTX 10xx) |
| Sviluppo | VS Code, Claude Code, Sublime Merge, Bruno, adb, Docker; ambienti node, rust, android, go, python, flutter, laravel che si accendono da soli nei progetti (direnv) |
| Terminale | Kitty con prompt Starship, fzf e zoxide |
| Giochi | Steam, GameMode |
| App | Chrome, Discord, ZapZap (WhatsApp), Spotify, VLC |
| Mouse G502 | Piper per DPI, tasti e luci |
| Dischi | HDD montato all'avvio: `/mnt/dati` (ext4, giochi e Docker) e `/mnt/condiviso` (NTFS, condiviso con Windows, con `~/Condivisa`); chiavette montate in automatico (udiskie); partizione di Windows nascosta |
| Salute dei dischi | smartd controlla SSD e HDD, test brevi ogni giorno e lunghi ogni settimana, notifica se un disco peggiora |
| Aggiornamenti | Ogni lunedì GitHub prepara una pull request con le versioni nuove (già controllate); approvata, sul PC compare la notifica "Aggiornamento disponibile" e un clic fa il rebuild |
| Ordine | Progetti in `~/Progetti`; ogni settimana si cancellano le vecchie versioni del sistema e le immagini Docker inutili; le cache non usate da 30 giorni si cancellano da sole |
| Aprire i file | Loupe (immagini), Papers (PDF), File Roller (archivi) |
| Programmi esterni | AppImage (per la Craft App Suite) e Flatpak con GNOME Software |

## Struttura

Un file per componente: per cambiare qualcosa apri il file con il suo nome. I valori usati in più punti stanno in due file soli:

- **`impostazioni.nix`**: utente, email, tastiera, font, arrotondamento degli angoli, bordi e spazi, altezza della barra, luce notturna, palette in uso.
- **`colori.nix`**: le palette (Monocromo, Catppuccin). Per cambiare colori a tutto il desktop basta cambiare `palette = "..."` in `impostazioni.nix`.

```
impostazioni.nix                valori condivisi da tutto il desktop
colori.nix                      palette di colori
flake.nix                       ingressi (NixOS 26.11, Home Manager, unstable per poche app), host e ambienti
ambienti.nix                    ambienti di sviluppo (node, rust, android...)
hosts/pc-fisso-matteo/          avvio dual boot, rete, lingua, utente
modules/                        sistema
  hyprland.nix                  Hyprland e servizi del desktop
  login.nix                     login grafico ReGreet, in Hyprland con lo sfondo animato
  audio.nix  bluetooth.nix  font.nix
  mouse.nix                     Piper per il G502
  memoria.nix                   swap compresso in RAM (zram)
  priorita.nix                  priorità automatica ai programmi (ananicy-cpp)
  portachiavi.nix               gnome-keyring per password e accessi
  cpu.nix                       Ryzen 7 5800X: amd-pstate, profili energetici
  nvidia.nix                    driver GTX 1060
  giochi.nix                    Steam e GameMode
  sviluppo.nix                  Docker (con docker compose) e nix-ld
  appimage.nix                  esecuzione delle AppImage
  flatpak.nix                   Flathub e GNOME Software
  windows.nix                   dischi NTFS e partizione di Windows nascosta
  hdd.nix                       HDD: /mnt/dati (ext4) e /mnt/condiviso (NTFS)
  salute-dischi.nix             smartd: controllo dei dischi con notifica
home/                           utente (Home Manager)
  hyprland/                     Hyprland in Lua, un file per sezione
    10-monitor.lua  20-nvidia.lua  30-avvio.lua  40-aspetto.lua
    50-barre-titolo.lua  60-regole.lua  70-scorciatoie.lua
  barra/                        barra in alto
    waybar.nix  stile.css       barra unica (lati)
    dock.nix                    dock a caratteri al centro della barra
    statistiche.nix             CPU, RAM, temperature e disco
    icone.nix                   Bluetooth
    spegnimento.nix             menu ⏻
  apps/                         browser, sviluppo, comunicazione, multimedia, sistema, file
  ambienti.nix                  direnv: accende l'ambiente giusto nei progetti
  git.nix                       identità Git e agente SSH
  dischi.nix                    montaggio automatico di dischi e chiavette
  cartelle.nix                  ~/Progetti, ~/Condivisa, pulizia della cache
  screenshot.nix                editor degli screenshot (Satty)
  luce-notturna.nix             luce notturna sempre accesa
  ricerca.nix                   ricerca stile Spotlight (Vicinae)
  terminale.nix  tema.nix  notifiche.nix
  sfondo/                       sfondo animato: shader (puntini.frag), temi (temi.nix) e comando "sfondo"
  salvaschermo.nix  blocco.nix
  permessi.nix                  richiesta della password per le app grafiche
  aggiornamenti.nix             notifica degli aggiornamenti e rebuild con un clic
```

## Installazione

Prerequisito: NixOS installato accanto a Windows (UEFI), con utente `matteo`.

L'HDD da 2 TB va diviso prima: circa 500 GB in **ext4 con etichetta `dati`** (solo NixOS), il resto resta NTFS con la sua etichetta `HDD2TB` (il disco A: di Windows). Le etichette sono in `impostazioni.nix` (`hdd`). Su Windows crea la cartella `A:\Condivisa`: su NixOS compare come `~/Condivisa`.

1. Attiva i flake: aggiungi `nix.settings.experimental-features = [ "nix-command" "flakes" ];` a `/etc/nixos/configuration.nix` e lancia `sudo nixos-rebuild switch`. Annota il valore di `system.stateVersion`.
2. Clona il repo:
   ```
   git clone https://github.com/Matt3010/nixos-desktop ~/nixos-desktop
   cd ~/nixos-desktop
   ```
3. Copia la configurazione hardware generata da NixOS e aggiungila a git (un flake vede solo i file tracciati):
   ```
   cp /etc/nixos/hardware-configuration.nix hosts/pc-fisso-matteo/
   git add hosts/pc-fisso-matteo/hardware-configuration.nix
   ```
4. Se il valore annotato al passo 1 non è `26.11`, sostituiscilo in `impostazioni.nix` (`stateVersion`).
5. Applica:
   ```
   sudo nixos-rebuild switch --flake ~/nixos-desktop#pc-fisso-matteo
   ```
6. Salva la configurazione hardware nel repository, così la prossima reinstallazione la ritrova (le versioni dei pacchetti sono già fissate in `flake.lock`):
   ```
   git commit -m "Configurazione hardware"
   git push
   ```
7. Riavvia: dal menu scegli NixOS, accedi dalla schermata di login.

## Dopo il primo avvio

- **Chiave SSH per GitHub**: `ssh-keygen -t ed25519`, poi incolla il contenuto di `~/.ssh/id_ed25519.pub` su GitHub in Settings → SSH and GPG keys. Per caricare modifiche alla configurazione: `git -C ~/nixos-desktop remote set-url --push origin git@github.com:Matt3010/nixos-desktop.git` (gli aggiornamenti continuano a scaricarsi senza accesso, il repo è pubblico).
- **Nascondere la partizione di Windows**: `lsblk -f`, copia l'UUID della partizione NTFS di Windows in `partizioniNascoste` dentro `impostazioni.nix` e fai il rebuild. Gli altri dischi restano visibili.
- **Dischi NTFS in sola lettura**: su Windows disattiva "Avvio rapido" nelle opzioni di risparmio energia.
- **Giochi sull'HDD**: in Steam, Impostazioni → Archiviazione → aggiungi la cartella `/mnt/dati/Giochi`.
- **Ambienti di sviluppo**: nella cartella di un progetto crea `.envrc` con la riga `use flake ~/nixos-desktop#node` (o `rust`, `android`, `go`, `python`, `flutter`, `laravel`) e lancia una volta `direnv allow`. Da lì l'ambiente si accende entrando nella cartella. La prima volta scarica gli strumenti; l'ambiente `android` contiene anche l'SDK e l'emulatore, ed è il più pesante.
- **Monitor**: apri `nwg-displays` (SUPER + Spazio, scrivi "nwg-displays"), trascina i monitor nella posizione reale e salva.
- **Dock**: le app si aggiungono o tolgono nella lista in `home/barra/dock.nix`.
- **Colori, font, angoli**: in `impostazioni.nix` e `colori.nix`; tema delle app, icone e cursore in `home/tema.nix`.
- **Sfondo**: SUPER + Spazio → scrivi "Sfondo" e scegli un tema (Onde, Nuvole, Casuale...) o lo stile dei puntini (Grana, Ordinato). Grandezza, velocità, contrasto e durata dei temi in `impostazioni.nix`, sezione `sfondo`.

## App installate a mano

Le app di nixpkgs si aggiungono nei file di `home/apps/`. Per quelle che non ci sono:

- **AppImage**: scarica il file dal sito del programma, `chmod +x` e aprilo.
- **Flatpak**: apri "Software" (SUPER + Spazio) e installa da Flathub, oppure `flatpak install flathub <nome>`.

Restano installate a ogni rebuild, ma non sono salvate nel repository: dopo una reinstallazione da zero vanno rimesse a mano.

## Craft App Suite

Non è in nixpkgs, si installa con il suo launcher:

1. Scarica `craft-launcher` in formato **AppImage** dalle release di [github.com/storytold](https://github.com/storytold).
2. Rendilo eseguibile: `chmod +x ~/Downloads/craft-launcher*.AppImage`
3. Aprilo e installa le app che ti servono: finiscono in `~/Applications`.

I pacchetti .deb e .rpm non funzionano su NixOS: usa sempre le AppImage.

## Controllo automatico

A ogni push GitHub verifica che la configurazione e gli ambienti di sviluppo si valutino senza errori e che i file Lua di Hyprland siano corretti, e prova lo shader dello sfondo con ogni tema (`.github/controllo.sh`). Non compila i pacchetti: un errore che compare solo sul PC resta possibile. Accanto a ogni commit compare una spunta verde o una X rossa; i dettagli sono nella scheda **Actions** del repository.

## Uso quotidiano

| Operazione | Comando |
| --- | --- |
| Applicare una modifica | `sudo nixos-rebuild switch --flake ~/nixos-desktop#pc-fisso-matteo` |
| Aggiornare tutto | arriva da solo: approva la pull request settimanale su GitHub, poi clicca la notifica sul PC (o SUPER + Spazio → "Aggiorna il sistema") |
| Tornare alla versione precedente | scegli la generazione precedente nel menu di avvio |

## Scorciatoie (facoltative)

| Tasti | Azione |
| --- | --- |
| SUPER + Spazio | Ricerca stile Spotlight (app, calcoli, file) |
| SUPER + Invio | Terminale |
| CTRL + R (nel terminale) | Cerca tra i comandi già usati |
| SUPER + E | File manager |
| SUPER + Q | Chiudi finestra |
| SUPER + F | Schermo intero |
| SUPER + V | Finestra flottante |
| SUPER + M | Mostra le finestre ridotte |
| SUPER + L | Blocca lo schermo |
| SUPER + 1…9 | Vai al workspace |
| SUPER + trascina | Sposta (sinistro) o ridimensiona (destro) la finestra |
| Stamp | Screenshot di un'area con editor (frecce, testo, sfocatura) |
| SHIFT + Stamp | Screenshot di un'area subito negli appunti |
