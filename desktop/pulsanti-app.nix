{ pkgs, lib, ... }:

# Su ogni finestra ci sono i pallini colorati (hyprland/50-barre-titolo.lua):
# qui si nascondono i pulsanti chiudi / ingrandisci / riduci che alcune app
# disegnano da sole, così non ce ne sono due.
# Discord, Steam e Bruno non hanno un'opzione per farlo: tengono i loro.
let
  jq = "${pkgs.jq}/bin/jq";
in
{
  # App GNOME e GTK (File, Visualizzatore immagini e documenti, Software...):
  # nessun pulsante nell'intestazione
  dconf.settings."org/gnome/desktop/wm/preferences".button-layout = ":";
  gtk.gtk3.extraConfig.gtk-decoration-layout = ":";
  gtk.gtk4.extraConfig.gtk-decoration-layout = ":";

  # VS Code e Chrome: barra del titolo "di sistema", cioè senza i loro
  # pulsanti. Si scrive solo quella voce nei loro file di impostazioni (il
  # resto resta com'è, e si può sempre cambiare dalle loro impostazioni).
  home.activation.pulsantiApp = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    imposta() { # imposta <file> <filtro jq>
      [ -s "$1" ] || echo '{}' > "$1"
      tmp=$(mktemp)
      if ${jq} "$2" "$1" > "$tmp"; then cat "$tmp" > "$1"; fi
      rm -f "$tmp"
    }
    mkdir -p "$HOME/.config/Code/User"
    imposta "$HOME/.config/Code/User/settings.json" '."window.titleBarStyle" = "native"'
    # Chrome riscrive il file quando si chiude: si cambia solo se è chiuso
    # (altrimenti alla prossima attivazione)
    chrome="$HOME/.config/google-chrome/Default/Preferences"
    if [ -f "$chrome" ] && ! ${pkgs.procps}/bin/pgrep -x chrome >/dev/null; then
      imposta "$chrome" '.browser.custom_chrome_frame = false'
    fi
  '';
}
