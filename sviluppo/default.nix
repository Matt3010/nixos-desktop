{ imp, ... }:

# Sviluppo: ambienti per linguaggio (ambienti.nix, importato da flake.nix),
# direnv, Docker e Git. Editor e altri programmi: app.nix, "Sviluppo".
{
  # parte di sistema
  imports = [
    ./docker.nix
  ];

  # parte del tuo utente
  home-manager.users.${imp.utente}.imports = [
    ./direnv.nix
    ./git.nix
  ];
}
