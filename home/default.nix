{ pkgs, ... }:

{
  programs.git.enable = true;

  # Stesso valore di system.stateVersion
  home.stateVersion = "26.11";
}
