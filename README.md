# nixos-desktop

Configurazione NixOS + Hyprland del PC fisso di Matteo: GTX 1060, due monitor Full HD, tastiera US, dual boot con Windows. Desktop minimale in stile terminale e usabile col mouse, con dock in alto e uno sfondo animato a puntini che fa anche da salvaschermo e da sfondo del login.

## Cosa c'è

| Parte | Programma |
| --- | --- |
| Desktop | Hyprland 0.57 (configurazione in Lua) |
| Barra in alto | Waybar: app, workspace, finestre ridotte di app fuori dal dock (solo se ce ne sono), statistiche (CPU e RAM; temperature passando col mouse, nella barra solo se critiche; clic per btop), icone, volume, orologio, spegnimento |
| Dock in alto | Simboli a caratteri al centro della barra: grigio chiusa, chiaro aperta, col colore d'accento attiva; clic apre o passa all'app, clic destro apre una finestra nuova |
| Ricerca stile Spotlight | Vicinae con SUPER + Spazio: app, calcolatrice, file, emoji |
| Barre del titolo | hyprbars: riduci (come su Windows: la finestra torna col clic sulla sua app nel dock), ingrandisci, chiudi; trascina per spostare. Su tutte le finestre: le app GNOME, Chrome e VS Code non mostrano i loro pulsanti (home/pulsanti-app.nix) |
| Login | ReGreet dentro un piccolo Hyprland, con lo sfondo animato a puntini |
| Portachiavi | gnome-keyring, sbloccato al login; usato da Chrome e VS Code |
| Luce notturna | Sempre accesa (hyprsunset, 4500 K), pulsante nella barra per spegnerla |
| Luminosità | Icona 󰖨 nella barra: rotella per cambiarla, clic per portare tutti e due i monitor a 30, 60 o 100% (ddcutil) |
| LED RGB | Sempre spenti (OpenRGB, all'avvio e dopo la sospensione) |
| Salvaschermo | Dopo 5 minuti barra e finestre spariscono e resta lo sfondo animato; blocco dopo 10, monitor spenti dopo 15; niente salvaschermo con un video o un gioco a schermo intero |
| Blocco schermo | hyprlock con orologio, sopra l'ultimo fotogramma dello sfondo |
| Sfondo | Animato a puntini, senza immagini (glpaper): 16 temi astratti o "casuale" che passa da uno all'altro; un unico sfondo su tutti e due i monitor, che combacia al bordo; si ferma quando le finestre coprono tutti e due i monitor, mentre giochi, a schermo bloccato o spento |
| Tema | Stile terminale: palette Monocromo (o Catppuccin), angoli di 6 px e font JetBrains Mono ovunque, adw-gtk3 scuro, icone Papirus, cursore Bibata |
| Avvio | GRUB con NixOS e Windows |
| Processore | Ryzen 7 5800X con amd-pstate e profili Bilanciato / Prestazioni / Risparmio; priorità automatica ai programmi (ananicy-cpp) |
| Scheda video | Driver NVIDIA 580 legacy (ultimo per la serie GTX 10xx) |
| Sviluppo | VS Code, Claude Code, Sublime Merge, Bruno, adb, Docker; ambienti node, rust, android, go, python, flutter, laravel che si accendono da soli nei progetti (direnv) |
| Terminale | Kitty con prompt Starship, fzf e zoxide |
| Giochi | Steam, GameMode |
| App | Chrome, Discord, ZapZap (WhatsApp), Spotify, VLC |
| Mouse G502 | Piper per DPI, tasti e luci |
| Dischi | Parte ext4 dell'HDD montata all'avvio in `/mnt/dati` (giochi e Docker); chiavette montate in automatico (udiskie); dischi di Windows nascosti, nessun disco condiviso |
| Salute dei dischi | smartd controlla SSD e HDD, test brevi ogni giorno e lunghi ogni settimana, notifica se un disco peggiora |
| Aggiornamenti | A mano, quando vuoi: "Aggiorna il sistema" ti mostra prima le modifiche nuove su GitHub e i programmi che cambiano versione, e installa solo se confermi; se qualcosa va storto il sistema resta com'era. Promemoria dopo 2 settimane senza aggiornare |
| Ordine | Progetti in `~/Progetti`; ogni settimana si cancellano le versioni del sistema oltre le ultime 5 e le immagini Docker inutili; le cache non usate da 30 giorni si cancellano da sole |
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
  hdd.nix                       HDD: /mnt/dati (ext4)
  salute-dischi.nix             smartd: controllo dei dischi con notifica
home/                           utente (Home Manager)
  hyprland/                     Hyprland in Lua, un file per sezione
    10-monitor.lua  30-avvio.lua  40-aspetto.lua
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
  cartelle.nix                  ~/Progetti, pulizia della cache
  screenshot.nix                editor degli screenshot (Satty)
  luce-notturna.nix             luce notturna sempre accesa
  ricerca.nix                   ricerca stile Spotlight (Vicinae)
  terminale.nix  tema.nix  notifiche.nix
  sfondo/                       sfondo animato: shader (puntini.frag), temi (temi.nix) e comando "sfondo"
  salvaschermo.nix  blocco.nix
  permessi.nix                  richiesta della password per le app grafiche
  aggiornamenti.nix             "Aggiorna il sistema" e promemoria
```

## Prima di installare (su Windows)

Il PC ha tre dischi: **Kingston 480 GB** (Windows, C:), **Crucial 240 GB** (oggi B:, diventerà tutto NixOS) e **HDD WD 2 TB** (A:).

1. **Salva il contenuto di B:** altrove: il Crucial verrà cancellato tutto.
2. **Fai spazio sull'HDD**: Gestione disco → clic destro su A: → Riduci volume di circa 921600 MB (900 GB per NixOS). Lascia lo spazio "Non allocato".
3. **Spegni l'avvio rapido**: apri il terminale come amministratore e lancia `powercfg /h off`.
4. **Prepara la chiavetta** (almeno 8 GB, verrà cancellata): da nixos.org scarica la **Graphical ISO image** di NixOS 26.11 (file `nixos-graphical-26.11…-x86_64-linux.iso`, circa 4 GB) e scrivila con Rufus: alla domanda sull'immagine ISOHybrid scegli **Scrivi in modalità immagine DD**.
5. **BIOS** (all'accensione tieni premuto Canc): Secure Boot **disattivato** (il driver NVIDIA non è firmato). Di solito: F7 (modalità avanzata) → Settings → Advanced → Windows OS Configuration → Secure Boot → **Disabled**, poi F10 per salvare (i nomi possono cambiare un po'). Il menu di avvio si apre con **F11**.
6. Collega il **cavo di rete** e tieni a portata di mano il telefono per entrare su GitHub.

## Installazione

1. Accendi il PC con la chiavetta inserita, premi **F11** e scegli la voce **UEFI: ...** della chiavetta. Nel menu di NixOS scegli la prima voce (se lo schermo resta nero, riavvia e scegli **Options → No modesetting →** la prima voce).
2. **Partizione `dati` sull'HDD**: l'installatore si apre da solo: chiudilo per ora. Apri **GParted** (dalla barra a sinistra; è in inglese), in alto a destra scegli il disco da **1,82 TiB**, clic destro su **unallocated** → **New**: File system **ext4**, Label **`dati`** → **Add** → menu Edit → **Apply All Operations** → **Apply** → Close. Chiudi GParted.
3. Riapri l'installatore (**Install System**, nella barra a sinistra) e scegli:
   - Lingua: Italiano. Posizione: Europa/Roma. **Tastiera: English (US)** (la stessa del desktop: con un'altra, una password con simboli al login non passerebbe).
   - Utente: il tuo nome, nome di accesso **`matteo`**, la tua password (almeno 8 caratteri) e spunta **"Usare la stessa password per l'account amministratore"**. Il nome del computer non lo chiede: lo mette la configurazione dopo.
   - Desktop: **GNOME** (serve solo per i prossimi passi, poi sparisce). Software non libero: lascia com'è.
   - Partizioni: in alto scegli il disco da **223,6 GiB (CT240BX500SSD1)**, **non** quello da 447 GiB (Windows) né quello da 1,82 TiB. Poi **Cancellare disco**, lascia vuota **Criptare il sistema**, swap: **No swap**.
   - Controlla il riepilogo (deve cancellare solo il CT240BX500SSD1) e installa. Alla fine spunta **Riavviare ora**, premi Fatto e togli la chiavetta quando lo schermo si spegne.
4. Entra in GNOME (se compare il benvenuto, saltalo), premi il tasto Windows, scrivi **console**, apri **Console** e lancia (git non c'è ancora: `nix-shell` lo presta solo per questa finestra):
   ```
   nix-shell -p git
   git clone https://github.com/Matt3010/nixos-desktop ~/nixos-desktop
   cd ~/nixos-desktop
   ```
5. Aggiungi la configurazione hardware di questo PC (un flake vede solo i file aggiunti a git):
   ```
   cp /etc/nixos/hardware-configuration.nix hosts/pc-fisso-matteo/
   git add hosts/pc-fisso-matteo/hardware-configuration.nix
   ```
6. Controlla la versione: `grep stateVersion /etc/nixos/configuration.nix`. Se non dice `26.11`, scrivi quel valore in `impostazioni.nix` (`stateVersion`).
7. Applica la tua configurazione (dura 20-60 minuti: scarica diversi GB e compila il driver NVIDIA, è normale; l'avviso "Git tree … is dirty" è normale):
   ```
   sudo env NIX_CONFIG="experimental-features = nix-command flakes" nixos-rebuild boot --flake ~/nixos-desktop#pc-fisso-matteo
   ```
8. Riavvia (`reboot`). Se parte Windows o di nuovo GNOME: F11 → **NixOS-boot**, e nel BIOS mettilo primo nell'ordine di avvio. Dal menu di NixOS puoi sempre scegliere anche Windows.

## Primo avvio

1. Accedi con `matteo` e la tua password.
2. Apri il terminale con **SUPER + Invio** e controlla il driver NVIDIA: `cat /sys/module/nvidia_drm/parameters/modeset` deve rispondere `Y`.
3. **Chiave SSH per GitHub** (serve per salvare le modifiche; scaricare funziona anche senza, il repo è pubblico):
   ```
   ssh-keygen -t ed25519
   cat ~/.ssh/id_ed25519.pub
   ```
   (a `ssh-keygen` premi Invio alle domande; la password della chiave è facoltativa). Copia con **Ctrl+Shift+C** la riga che compare e incollala su GitHub in Settings → SSH and GPG keys → New SSH key. Poi:
   ```
   git -C ~/nixos-desktop remote set-url --push origin git@github.com:Matt3010/nixos-desktop.git
   ssh -T git@github.com
   ```
   (alla domanda rispondi `yes`).
4. Salva la configurazione hardware su GitHub (finché non lo fai, l'aggiornamento te lo ricorda come modifica non salvata):
   ```
   git -C ~/nixos-desktop commit -m "Configurazione hardware"
   git -C ~/nixos-desktop push
   ```
   Se un giorno reinstalli, rifai i passi 5-7 dell'installazione: il file nuovo sostituisce questo (i dischi riformattati cambiano identificativi).
5. **Steam**: aprilo, accedi, poi Impostazioni → Archiviazione → aggiungi la cartella **/mnt/dati/Giochi** e rendila predefinita (⋯ → Rendi predefinita): così i giochi vanno sull'HDD e non riempiono l'SSD.

## Dopo il primo avvio

- **Giochi sull'HDD**: in Steam, Impostazioni → Archiviazione → aggiungi la cartella `/mnt/dati/Giochi`.
- **Ambienti di sviluppo**: nella cartella di un progetto crea `.envrc` con la riga `use flake ~/nixos-desktop#node` (o `rust`, `android`, `go`, `python`, `flutter`, `laravel`) e lancia una volta `direnv allow`. Da lì l'ambiente si accende entrando nella cartella. La prima volta scarica gli strumenti; l'ambiente `android` contiene anche l'SDK e l'emulatore, ed è il più pesante.
- **Monitor**: apri `nwg-displays` (SUPER + Spazio, scrivi "nwg-displays"), trascina i monitor nella posizione reale e salva (Apply): la scelta finisce in `~/.config/hypr/monitors.conf` e vale anche ai prossimi accessi.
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
2. Rendilo eseguibile: `chmod +x /mnt/dati/Scaricati/craft-launcher*.AppImage`
3. Aprilo e installa le app che ti servono: finiscono in `~/Applications`.

I pacchetti .deb e .rpm non funzionano su NixOS: usa sempre le AppImage.

## Controllo automatico

A ogni push GitHub verifica che la configurazione e gli ambienti di sviluppo si valutino senza errori e che i file Lua di Hyprland siano corretti, e prova lo shader dello sfondo con ogni tema (`.github/controllo.sh`). Non compila i pacchetti: un errore che compare solo sul PC resta possibile. Accanto a ogni commit compare una spunta verde o una X rossa; i dettagli sono nella scheda **Actions** del repository.

## Uso quotidiano

| Operazione | Comando |
| --- | --- |
| Applicare una modifica | `sudo nixos-rebuild switch --flake ~/nixos-desktop#pc-fisso-matteo` |
| Salvare una modifica su GitHub | `git -C ~/nixos-desktop commit -am "cosa hai cambiato"` e poi `git -C ~/nixos-desktop push` |
| Aggiungere un file nuovo | `git -C ~/nixos-desktop add percorso/del/file.nix` prima di applicare (un file non aggiunto a git per NixOS non esiste) |
| Aggiornare tutto | SUPER + Spazio → "Aggiorna il sistema" (o clic sul promemoria): mostra cosa cambia e chiede prima di installare |
| Tornare alla versione precedente | vedi "Se il PC non parte dopo un aggiornamento" qui sotto |

## Se il PC non parte dopo un aggiornamento

1. Nel menu di avvio scegli **NixOS - All configurations** e poi la voce con la **data di prima dell'aggiornamento** (sono in ordine dalla più recente). Se non parte, prova la successiva.
2. Se il PC parte ma il login o il desktop non compaiono, premi **Ctrl + Alt + F2** ed entra con utente e password.
3. Rendi definitiva la versione di prima (la scelta nel menu vale per un solo avvio):
   ```
   sudo nixos-rebuild switch --rollback --no-reexec
   ```
4. Riporta indietro anche le versioni dei pacchetti, così un `nixos-rebuild switch` fatto a mano non reinstalla quelle rotte. Controlla che l'ultimo salvataggio sia "Aggiornamento pacchetti" con `git -C ~/nixos-desktop log -1 --stat`, poi `git -C ~/nixos-desktop revert --no-edit HEAD` e `git -C ~/nixos-desktop push`. Riprova ad aggiornare tra qualche giorno (l'aggiornamento riscarica comunque le versioni nuove).
5. Se parte subito Windows senza menu: all'accensione apri il menu di avvio del BIOS (F11 sulle schede MSI) e scegli NixOS, oppure nel BIOS rimetti NixOS primo.

## Scorciatoie (facoltative)

| Tasti | Azione |
| --- | --- |
| SUPER + Spazio | Ricerca stile Spotlight (app, calcoli, file) |
| SUPER + Invio | Terminale |
| CTRL + R (nel terminale) | Cerca tra i comandi già usati |
| SUPER + E | File manager |
| SUPER + Q | Chiudi finestra |
| SUPER + F | Schermo intero |
| SUPER + V | Cronologia degli appunti (come su Windows) |
| SUPER + . | Emoji |
| ALT + Tab | Elenco delle finestre aperte, per passare da una all'altra |
| SUPER + SHIFT + V | Finestra libera / affiancata |
| SUPER + SHIFT + C | Prendi un colore dallo schermo (codice negli appunti) |
| Play, Avanti, Indietro | Musica e video (Spotify, Chrome, VLC...) |
| SUPER + L | Blocca lo schermo |
| SUPER + 1…8 | Vai al workspace (1-4 monitor sinistro, 5-8 destro) |
| SUPER + trascina | Sposta (sinistro) o ridimensiona (destro) la finestra |
| Stamp o SUPER + SHIFT + S | Screenshot: trascina per un'area o clicca su una finestra, poi editor (frecce, testo, sfocatura) |
| SUPER + Stamp | Screenshot di tutto il monitor, con editor |
| SHIFT + Stamp | Screenshot di un'area o finestra subito negli appunti |
