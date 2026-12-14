{ pkgs, ... }:

# Browser
{
  home.packages = with pkgs; [
    # usa il portachiavi per le password salvate
    (google-chrome.override {
      commandLineArgs = "--password-store=gnome-libsecret";
    })
  ];
}
