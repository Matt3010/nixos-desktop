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

  # --- Dischi ---
  # Partizioni da NON mostrare né montare (es. quella di Windows).
  # Dopo l'installazione lancia  lsblk -f  e copia qui l'UUID della
  # partizione NTFS di Windows (la più grande sull'SSD di Windows), es.:
  #   partizioniNascoste = [ "01DA2B3C4D5E6F70" ];
  # Tutti gli altri dischi restano visibili e si montano da soli.
  partizioniNascoste = [ ];

  # Sfondo animato a puntini (home/sfondo): tema e stile di partenza (poi si
  # cambiano dalla ricerca, "Sfondo: ..."), e i valori fissi
  sfondo = {
    tema = "casuale"; # onde, nuvole, cerchi, mappa, plasma, dune, vortice, aurora, celle, gocce, casuale
    stile = "grana"; # grana (puntini sparsi) o ordinato (griglia)
    puntini = 4; # grandezza dei puntini, in pixel
    velocita = 1.0; # 0.5 metà, 2.0 il doppio
    contrasto = 1.2; # più alto: più bianco e più nero
    durata = 600; # casuale: secondi di ogni tema (600 = 10 minuti)
    transizione = 8; # casuale: secondi del passaggio da un tema all'altro
    fps = 30; # fotogrammi al secondo: bastano per un movimento lento
  };

  # HDD da 2 TB, montato all'avvio (modules/hdd.nix). Sono le etichette
  # delle due partizioni:
  hdd = {
    dati = "dati"; # ext4, solo NixOS: giochi Steam e Docker → /mnt/dati
    condiviso = "HDD2TB"; # NTFS, il disco A: di Windows → /mnt/condiviso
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
}
