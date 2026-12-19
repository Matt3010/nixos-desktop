{ ... }:

# Portachiavi: custodisce le password e gli accessi delle app
# (VS Code con GitHub e Settings Sync, password salvate in Chrome).
# Si sblocca da solo con la tua password, quando la scrivi nella schermata
# di accesso (che è quella di blocco, desktop/login.nix).
# "Password e chiavi" (Seahorse) (SUPER + Spazio) per vederlo.
{
  services.gnome.gnome-keyring.enable = true;
  # le chiavi SSH le tiene ssh-agent (sviluppo/git.nix): un agente solo
  services.gnome.gcr-ssh-agent.enable = false;
  # greetd avvia il portachiavi all'accesso; la schermata di blocco lo
  # sblocca con la password che ci scrivi
  security.pam.services.greetd.enableGnomeKeyring = true;
  security.pam.services.hyprlock.enableGnomeKeyring = true;
  programs.seahorse.enable = true;
}
