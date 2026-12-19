{ pkgs, ... }:

# Priorità automatica ai programmi (ananicy-cpp con le regole di CachyOS):
# compilazioni, Docker, aggiornamenti e simili lavorano con priorità più
# bassa, così il desktop e l'app che stai usando restano reattivi.
{
  services.ananicy = {
    enable = true;
    package = pkgs.ananicy-cpp;
    rulesProvider = pkgs.ananicy-rules-cachyos;
  };
}
