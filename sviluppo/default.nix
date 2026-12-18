{ imp, ... }:

# ===================================================================
#  SVILUPPO
# ===================================================================
#    ambienti.nix    gli ambienti per linguaggio (node, rust, android...):
#                    nella cartella di un progetto un file .envrc con
#                    use flake ~/nixos-desktop#node   (README, "Come fare per")
#    direnv.nix      accende da solo l'ambiente quando entri nel progetto
#    docker.nix      Docker (immagini e volumi: impostazioni.nix → posti.docker)
#    git.nix         il tuo nome per Git e la chiave SSH
#  Editor e altri programmi di sviluppo: app.nix, sezione "Sviluppo".
# ===================================================================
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
