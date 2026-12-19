{ config, imp, ... }:

# Accesso: greetd apre subito il desktop col tuo utente, e la prima cosa
# che parte è la schermata di blocco (hyprland/30-avvio.lua), che fa da
# schermata di accesso.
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
