{ imp, ... }:

# Configurazione utente: ogni file è un componente del desktop
{
  imports = [
    ./hyprland
    ./barra
    ./apps
    ./terminale.nix
    ./ambienti.nix
    ./git.nix
    ./dischi.nix
    ./cartelle.nix
    ./screenshot.nix
    ./luce-notturna.nix
    ./luminosita.nix
    ./ricerca.nix
    ./tema.nix
    ./pulsanti-app.nix
    ./sfondo
    ./notifiche.nix
    ./salvaschermo.nix
    ./blocco.nix
    ./permessi.nix
    ./aggiornamenti.nix
  ];

  # Si imposta in impostazioni.nix
  home.stateVersion = imp.stateVersion;
}
