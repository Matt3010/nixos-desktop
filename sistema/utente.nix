{ imp, ... }:

# Il tuo utente (nome e nome completo sono in impostazioni.nix).
{
  users.users.${imp.utente} = {
    isNormalUser = true;
    uid = 1000; # il primo utente creato dall'installazione
    description = imp.nomeCompleto;
    # wheel: può usare sudo; video: luminosità; docker: Docker senza sudo
    extraGroups = [ "wheel" "networkmanager" "video" "docker" ];
  };

  # pkexec: le app grafiche (es. GParted) chiedono la password in una
  # finestra invece che nel terminale (desktop/permessi.nix)
  security.polkit.enablePkexecWrapper = true;

  system.stateVersion = imp.stateVersion;
  home-manager.users.${imp.utente}.home.stateVersion = imp.stateVersion;
}
