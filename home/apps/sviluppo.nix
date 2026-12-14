{ pkgs, ... }:

# Editor e strumenti di sviluppo
{
  home.packages = with pkgs; [
    vscode
    sublime-merge # client Git, il più simile a Fork (che non esiste per Linux)
  ];
}
