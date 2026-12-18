{ imp, ... }:

# Rete: NetworkManager (cavo e Wi-Fi). Il nome del PC è in impostazioni.nix.
{
  networking.hostName = imp.hostname;
  networking.networkmanager.enable = true;
  # Non aspettare la rete prima del login: col cavo si collega subito dopo
  systemd.services.NetworkManager-wait-online.enable = false;
}
