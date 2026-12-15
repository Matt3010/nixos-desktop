{ ... }:

# Finestra che chiede la password quando un'app grafica deve fare
# un'operazione da amministratore (es. GNOME Software che installa
# un'app Flatpak per tutto il sistema). Senza, quelle operazioni
# fallirebbero in silenzio.
{
  services.hyprpolkitagent.enable = true;
}
