{ config, imp, ... }:

# Accesso: greetd apre subito il desktop col tuo utente, e la prima cosa
# che parte è la schermata di blocco (hyprland/30-avvio.lua), che fa da
# schermata di accesso.
# All'accensione parte come sessione normale (initial_session): da
# "default_session" logind la tratterebbe come la schermata di login e
# rifiuterebbe di bloccarla. Dopo "Esci" (menu ⏻) riparte da default_session;
# il blocco funziona lo stesso, perché "blocca" non passa da logind.
# Se un giorno serve un secondo utente, qui va rimesso un login con la
# scelta dell'utente (es. ReGreet).
let
  sessione = {
    command = "${config.programs.hyprland.package}/bin/start-hyprland";
    user = imp.utente;
  };
in
{
  services.greetd = {
    enable = true;
    settings = {
      initial_session = sessione;
      default_session = sessione;
    };
  };
}
