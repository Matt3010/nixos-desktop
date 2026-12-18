{ imp, ... }:

# Il tuo utente: nome, gruppi e versione della configurazione.
# Nome utente e nome completo sono in impostazioni.nix.
{
  users.users.${imp.utente} = {
    isNormalUser = true;
    uid = 1000; # il primo utente creato dall'installazione; usato da sistema/hdd.nix
    description = imp.nomeCompleto;
    # wheel: può usare sudo; video: luminosità; docker: Docker senza sudo
    extraGroups = [ "wheel" "networkmanager" "video" "docker" ];
  };

  # Versione con cui è stata installata la configurazione: si imposta in
  # impostazioni.nix e non si cambia dopo l'installazione
  system.stateVersion = imp.stateVersion;
  home-manager.users.${imp.utente}.home.stateVersion = imp.stateVersion;
}
