# Impostazioni condivise da tutta la configurazione.
# Cambia un valore qui, fai il rebuild, e vale ovunque.
rec {
  # --- Tu e il PC ---
  utente = "matteo";
  nomeCompleto = "Matteo Scanferla";
  email = "73390839+Matt3010@users.noreply.github.com"; # usata da Git: indirizzo anonimo di GitHub, il repo è pubblico
  hostname = "pc-fisso-matteo";
  # NON cambiarlo: lascia il valore che NixOS ha scritto in /etc/nixos/configuration.nix
  stateVersion = "26.11";

  # --- Hardware ---
  # Se cambi scheda video o processore, scrivilo qui e lancia  applica :
  # driver, decodifica dei video e temperature nella barra si adattano.
  schedaVideo = "nvidia-gtx10"; # nvidia-gtx10 (GTX 9xx e 10xx), nvidia (RTX 20xx e successive), amd, intel
  processore = "amd"; # amd (Ryzen) o intel
  # Con un processore nuovo cambia anche la scheda madre: rigenera pure il
  # file dell'hardware (README, "Come fare per…").

  # --- Dischi ---
  # Il PC ha tre dischi:
  #
  #   SSD Crucial 240 GB   NixOS: sistema, programmi, la tua home
  #                        (pc/hardware-configuration.nix, scritto
  #                        dall'installazione: non si tocca)
  #   SSD Kingston 480 GB  Windows (C:): tutto il disco
  #   HDD WD 2 TB          963 GB per Windows (A:, NTFS)
  #                        900 GB per NixOS: la partizione "dati" (ext4),
  #                        aperta in /mnt/dati, per le cose grandi (posti)
  #
  # Avvio: il menu all'accensione fa scegliere tra NixOS e Windows
  # (sistema/avvio.nix); Windows lo trova da solo, non serve scrivere nulla.
  #
  # Le parti di Windows sono nascoste: NixOS non le mostra e non le apre
  # mai, così non le può rovinare (sistema/windows.nix). Si riconoscono dal
  # numero di serie del disco, che non cambia mai, nemmeno spostando i
  # cavi (lo vedi con:  lsblk -o NAME,SIZE,MODEL,SERIAL ).
  # Se cambi un disco, scrivi qui il numero di serie di quello nuovo.
  discoWindows = "50026B7782FD7C96"; # Kingston: tutto il disco
  discoHdd = "WD-WCC4M4LR9625"; # HDD: tutto tranne la partizione dati

  # La partizione dati dell'HDD si riconosce dall'etichetta (si dà quando
  # la crei, con GParted) e si apre in questa cartella
  hdd = {
    dati = "dati";
    cartella = "/mnt/dati";
  };

  # --- Monitor ---
  # Si riconoscono da modello e numero di serie, che non cambiano nemmeno
  # spostando i cavi (li vedi con:  hyprctl monitors , riga "description").
  # Risoluzione e frequenza si scelgono da sole (le più alte); la posizione
  # si sistema col mouse con nwg-displays (README).
  monitor = {
    # da sinistra a destra: il primo ha i workspace 1-4, il secondo 5-8...
    elenco = [
      "Acer Technologies KB272HL H TNEEE0013W01"
      "Acer Technologies QG271 E 8413095B23W01"
    ];
    workspace = 4; # quanti per monitor (SUPER + 1…9 arriva fino al 9)
    # quello principale (1 = il primo dell'elenco): i temi dello sfondo con
    # un centro (vortice, tunnel...) stanno qui, non a cavallo tra i monitor
    principale = 2;
  };

  # Sfondo animato a puntini (desktop/sfondo): tema e stile di partenza (poi si
  # cambiano dalla ricerca, "Sfondo: ..."), e i valori fissi
  sfondo = {
    tema = "casuale"; # un nome da desktop/sfondo/temi.nix (onde, nuvole...) o casuale
    stile = "grana"; # grana (puntini sparsi) o ordinato (griglia)
    puntini = 4; # grandezza dei puntini, in pixel
    velocita = 1.0; # 0.5 metà, 2.0 il doppio
    contrasto = 1.2; # più alto: più bianco e più nero
    durata = 600; # casuale: secondi di ogni tema (600 = 10 minuti)
    transizione = 8; # casuale: secondi del passaggio da un tema all'altro
    fps = 30; # fotogrammi al secondo: bastano per un movimento lento
  };

  # --- Posti: dove finisce ogni cosa ---
  # Le cose grandi sull'HDD, il resto sull'SSD (nella tua home, veloce).
  # Cambi un percorso, lanci  applica , e tutto segue: le cartelle nuove si
  # creano da sole, ma i file già salvati non si spostano (spostali tu).
  # I dati dei programmi (impostazioni, chat, cache) restano in ~/.config,
  # ~/.local/share e ~/.cache: sono piccoli e sull'SSD le app sono veloci.
  posti = {
    # sull'HDD
    giochi = "${hdd.cartella}/Giochi"; # Steam: va scelta una volta in Steam (README)
    docker = "${hdd.cartella}/docker"; # immagini e volumi di Docker
    scaricati = "${hdd.cartella}/Scaricati"; # i download di Chrome e delle altre app
    android = "${hdd.cartella}/Android"; # emulatori Android
    # sull'SSD, nella home
    progetti = "/home/${utente}/Progetti";
    documenti = "/home/${utente}/Documenti";
    immagini = "/home/${utente}/Immagini";
    screenshot = "/home/${utente}/Immagini/Screenshot";
    video = "/home/${utente}/Video";
    musica = "/home/${utente}/Musica";
  };

  # --- Lingua e tastiera ---
  fusoOrario = "Europe/Rome";
  lingua = "it_IT.UTF-8";
  tastiera = "us";

  # --- Colori: nome di una palette in colori.nix ---
  palette = "monocromo";
  colori = (import ./colori.nix).${palette};

  # --- Font ---
  font = {
    mono = "JetBrainsMono Nerd Font"; # interfaccia, barra, terminale
    pacchettoMono = "jetbrains-mono"; # il suo pacchetto, in pkgs.nerd-fonts
    testo = "Inter"; # siti e app che non indicano un font
    dimensione = 10;
    dimensioneTerminale = 11;
  };

  # --- Forme e spazi (in pixel) ---
  aspetto = {
    arrotondamento = 6; # angoli di finestre, barra, menu, notifiche...
    bordo = 1; # spessore del bordo delle finestre
    spazioTraFinestre = 4;
    spazioDalBordo = 8; # tra finestre/barra e bordo dello schermo
    altezzaBarra = 30;
  };

  # --- Luce notturna (6500 = neutra, 4500 = calda, 3500 = molto calda) ---
  temperaturaLuceNotturna = 4500;

  # --- Luminosità dei monitor: quanto cambia a ogni scatto della rotella (%) ---
  passoLuminosita = 10;

  # --- Schermo: minuti senza usare il PC prima di... ---
  schermo = {
    salvaschermo = 5; # resta solo lo sfondo che si muove
    blocco = 30; # schermo bloccato
    spegnimento = 45; # monitor spenti
  };

  # --- Aggiornamenti (sistema/aggiornamenti.nix) ---
  aggiornamenti = {
    promemoria = 14; # giorni senza aggiornare prima del promemoria
    versioni = 5; # versioni del sistema tenute per tornare indietro
  };
}
