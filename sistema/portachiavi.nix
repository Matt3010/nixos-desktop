{ ... }:

# Portachiavi: custodisce le password e gli accessi delle app
# (VS Code con GitHub e Settings Sync, password salvate in Chrome).
# Si sblocca da solo al login con la tua password.
# "Password e chiavi" (Seahorse) (SUPER + Spazio) per vederlo.
{
  services.gnome.gnome-keyring.enable = true;
  # le chiavi SSH le tiene ssh-agent (sviluppo/git.nix): un agente solo
  services.gnome.gcr-ssh-agent.enable = false;
  security.pam.services.greetd.enableGnomeKeyring = true;
  programs.seahorse.enable = true;
}
