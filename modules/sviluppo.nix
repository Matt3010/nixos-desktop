{ ... }:

{
  # Docker (l'utente è già nel gruppo "docker", niente sudo).
  # Include già "docker compose".
  virtualisation.docker.enable = true;

  # Permette di eseguire programmi scaricati da internet e compilati per
  # Linux "normale" (es. le versioni di Node installate da nvm)
  programs.nix-ld.enable = true;
}
