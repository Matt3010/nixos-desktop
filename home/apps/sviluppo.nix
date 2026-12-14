{ pkgs, ... }:

# Editor e strumenti di sviluppo
{
  home.packages = with pkgs; [
    vscode
    bruno # test delle API, alternativa open source a Postman
    sublime-merge # client Git, il più simile a Fork (che non esiste per Linux)
  ];
}
