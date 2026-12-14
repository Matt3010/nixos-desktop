{ ... }:

# Portachiavi: custodisce le password e gli accessi delle app
# (VS Code con GitHub e Settings Sync, password salvate in Chrome).
# Si sblocca da solo al login con la tua password.
# "Password e chiavi" (Seahorse) nella griglia delle app per vederlo.
{
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;
  programs.seahorse.enable = true;
}
