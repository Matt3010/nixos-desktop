{ ... }:

# direnv accende da solo l'ambiente di sviluppo giusto quando entri nella
# cartella di un progetto con un file .envrc (vedi ambienti.nix).
# nix-direnv lo tiene in memoria: le volte successive si apre all'istante.
{
  programs.direnv = {
    enable = true;
    enableBashIntegration = true;
    nix-direnv.enable = true;
    config.global.hide_env_diff = true; # niente elenco di variabili a ogni cd
  };
}
