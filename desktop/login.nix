{ config, imp, ... }:

# Accesso: la schermata di accesso è la stessa del blocco (desktop/blocco.nix).
# All'accensione greetd apre subito il desktop col tuo utente, e la prima
# cosa che parte è la schermata di blocco (hyprland/30-avvio.lua): orologio
# e password, il desktop dietro non si vede. La password sblocca anche il
# portachiavi (sistema/portachiavi.nix).
# Anche "Esci" (menu ⏻) riporta qui: il desktop riparte già bloccato.
# Se un giorno serve un secondo utente, qui va rimesso un login con la
# scelta dell'utente (es. ReGreet).
{
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${config.programs.hyprland.package}/bin/start-hyprland";
      user = imp.utente;
    };
  };
}
