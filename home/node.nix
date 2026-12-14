{ pkgs, ... }:

# Node.js gestito con nvm, come su qualsiasi altra distribuzione.
# Primo avvio:  nvm install --lts  (installa Node e npm)
#               nvm alias default lts/*
# Le versioni finiscono in ~/.nvm; nei progetti con .nvmrc basta "nvm use".
# I binari di Node scaricati da nvm funzionano grazie a nix-ld
# (modules/sviluppo.nix).
let
  nvm = pkgs.fetchgit {
    url = "https://github.com/nvm-sh/nvm";
    rev = "2c3c81460220c3164d991cfcd68f130dc85e25e2"; # v0.42.0
    hash = "sha256-o6X7YsIlm82Mi29XMp3I48RrK2FhWXRO1qP/n7fiLx4=";
  };
in
{
  programs.bash = {
    enable = true;
    initExtra = ''
      export NVM_DIR="$HOME/.nvm"
      mkdir -p "$NVM_DIR"
      source ${nvm}/nvm.sh
      source ${nvm}/bash_completion
    '';
  };
}
