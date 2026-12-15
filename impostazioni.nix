# Impostazioni condivise da tutta la configurazione.
# Cambia un valore qui, fai il rebuild, e vale ovunque.
rec {
  # --- Tu e il PC ---
  utente = "matteo";
  nomeCompleto = "Matteo Scanferla";
  email = "73390839+Matt3010@users.noreply.github.com"; # usata da Git
  hostname = "pc-fisso-matteo";
  # NON cambiarlo: lascia il valore che NixOS ha scritto in /etc/nixos/configuration.nix
  stateVersion = "26.11";

  # --- Lingua e tastiera ---
  fusoOrario = "Europe/Rome";
  lingua = "it_IT.UTF-8";
  tastiera = "us";

  # --- Colori: nome di una palette in colori.nix ---
  palette = "catppuccin";
  colori = (import ./colori.nix).${palette};

  # --- Font ---
  font = {
    mono = "JetBrainsMono Nerd Font"; # interfaccia, barra, terminale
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
