{ lib, ... }:

# Portachiavi: custodisce le password e gli accessi delle app
# (VS Code con GitHub e Settings Sync, password salvate in Chrome).
# Si sblocca da solo con la tua password, quando la scrivi nella schermata
# di accesso (che è quella di blocco, desktop/login.nix).
# "Password e chiavi" (Seahorse) (SUPER + Spazio) per vederlo.
{
  services.gnome.gnome-keyring.enable = true;
  # le chiavi SSH le tiene ssh-agent (sviluppo/git.nix): un agente solo
  services.gnome.gcr-ssh-agent.enable = false;
  # Un portachiavi solo: lo avvia Hyprland prima della schermata di blocco
  # (hyprland/30-avvio.lua), e la schermata di blocco lo sblocca con la
  # password che ci scrivi. Il login non lo avvia: con l'accesso automatico
  # non ha la password, e ne partirebbe un secondo, bloccato, che è quello
  # che poi usano le app (la finestra "Unlock Login Keyring")
  security.pam.services.greetd.enableGnomeKeyring = false;
  security.pam.services.login.enableGnomeKeyring = lib.mkForce false;
  security.pam.services.hyprlock.enableGnomeKeyring = true;
  programs.seahorse.enable = true;
}
