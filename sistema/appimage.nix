{ ... }:

# Esegue le AppImage con un doppio clic o da terminale: per programmi che
# non sono in nixpkgs, come la Craft App Suite ("craft-launcher" da
# github.com/storytold, chmod +x e aprilo).
{
  programs.appimage = {
    enable = true;
    binfmt = true;
  };
}
