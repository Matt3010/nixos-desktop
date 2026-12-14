{ ... }:

# Monta da solo i dischi (Windows, chiavette USB) all'accesso:
# compaiono nel file manager e in /run/media/matteo/
{
  services.udiskie = {
    enable = true;
    automount = true;
    notify = true;
    tray = "never";
  };
}
