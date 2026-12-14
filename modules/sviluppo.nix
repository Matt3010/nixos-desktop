{ pkgs, ... }:

{
  # Docker (l'utente è già nel gruppo "docker", niente sudo)
  virtualisation.docker.enable = true;

  environment.systemPackages = with pkgs; [
    docker-compose
  ];

  # Entra da solo nell'ambiente del progetto quando fai cd nella cartella
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  # Permette di eseguire programmi scaricati da internet e compilati per
  # Linux "normale" (es. le versioni di Node installate da nvm)
  programs.nix-ld.enable = true;
}
