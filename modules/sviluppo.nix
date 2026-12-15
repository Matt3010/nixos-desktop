{ ... }:

{
  # Docker (l'utente è già nel gruppo "docker", niente sudo).
  # Include già "docker compose".
  virtualisation.docker.enable = true;

  # Permette di eseguire programmi scaricati da internet e compilati per
  # Linux "normale" (es. estensioni di VS Code, strumenti scaricati da npm)
  programs.nix-ld.enable = true;
}
