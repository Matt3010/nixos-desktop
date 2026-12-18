{ ... }:

# Esegue le AppImage con un doppio clic o da terminale, come su altre distro.
# Serve per programmi che non sono in nixpkgs, come la Craft App Suite:
# scarica "craft-launcher" in formato AppImage da github.com/storytold,
# rendilo eseguibile (chmod +x) e aprilo; le app installate dal launcher
# finiscono in ~/Applications.
{
  programs.appimage = {
    enable = true;
    binfmt = true;
  };
}
