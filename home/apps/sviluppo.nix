{ pkgs, unstable, ... }:

# Editor e strumenti di sviluppo
{
  home.packages = with pkgs; [
    # usa il portachiavi per l'accesso a GitHub e Settings Sync
    (vscode.override {
      commandLineArgs = "--password-store=gnome-libsecret";
    })
    bruno # test delle API, alternativa open source a Postman
    sublime-merge # client Git, il più simile a Fork (che non esiste per Linux)
    android-tools # adb: Fire Stick ed emulatori
    unstable.claude-code # da unstable: resta sempre aggiornato
  ];
}
