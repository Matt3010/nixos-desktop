{ ... }:

{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
  };

  # Ottimizza CPU e GPU mentre giochi (opzione di lancio Steam: gamemoderun %command%)
  programs.gamemode.enable = true;
}
