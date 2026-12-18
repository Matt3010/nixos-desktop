#!/usr/bin/env bash
# Controllo della configurazione, usato da GitHub (controllo.yml): verifica che il sistema e gli ambienti di sviluppo si
# valutino senza errori e che i file Lua di Hyprland siano scritti bene.
set -euo pipefail

host=$(nix eval --raw --impure --expr '(import ./impostazioni.nix).hostname')

# Prima dell'installazione il repository non ha ancora la configurazione
# hardware del PC: ne usa una d'esempio solo per il controllo.
hw="pc/hardware-configuration.nix"
if [ ! -f "$hw" ]; then
  cat > "$hw" <<'FINE'
{ lib, ... }: {
  fileSystems."/" = { device = "/dev/disk/by-label/nixos"; fsType = "ext4"; };
  fileSystems."/boot" = { device = "/dev/disk/by-label/boot"; fsType = "vfat"; };
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
FINE
  git add -N "$hw"
fi

echo "== Sistema"
nix eval --raw ".#nixosConfigurations.$host.config.system.build.toplevel.drvPath"
echo

echo "== Ambienti di sviluppo"
for amb in $(nix eval --raw .#devShells.x86_64-linux --apply 'a: builtins.concatStringsSep " " (builtins.attrNames a)'); do
  printf '%s: ' "$amb"
  nix eval --raw ".#devShells.x86_64-linux.$amb.drvPath"
  echo
done

echo "== File Lua di Hyprland"
# stessa versione di Lua di Hyprland, presa dal flake.lock
nix shell --inputs-from . nixpkgs#lua5_5 -c sh -c 'for f in desktop/hyprland/*.lua; do luac -p "$f" || exit 1; done'

echo "== Sfondo a puntini"
# lo shader deve avere solo caratteri ASCII, anche nei commenti
if LC_ALL=C grep -n '[^ -~	]' desktop/sfondo/puntini.frag; then
  echo "puntini.frag: caratteri non ASCII (accenti?) nelle righe sopra"; exit 1
fi
# compila il comando (controlla lo script e la modifica a glpaper) e
# verifica lo shader di ogni tema con ogni stile
sfondo="$(nix build --no-link --print-out-paths .#sfondo)/bin/sfondo"
temi=$("$sfondo" temi)
nix shell --inputs-from . nixpkgs#glslang -c bash -c '
  for tema in $1; do
    for stile in grana ordinato; do
      { echo "#version 100"; "$0" shader "$tema" "$stile"; } > /tmp/sfondo.frag
      glslangValidator /tmp/sfondo.frag >/dev/null \
        || { echo "shader $tema/$stile:"; glslangValidator /tmp/sfondo.frag; exit 1; }
    done
  done' "$sfondo" "$temi"
echo "$(echo "$temi" | wc -l) temi × 2 stili"
# quali monitor sono coperti dalle finestre: DP-1 ha una finestra
# affiancata, HDMI-A-1 solo una fluttuante, DP-2 una tra le ridotte aperte
risultato=$(nix shell --inputs-from . nixpkgs#jq -c jq -r -f desktop/sfondo/coperti.jq --argjson c '[
  {"mapped":true,"hidden":false,"floating":false,"fullscreen":0,"workspace":{"address":"0xa"}},
  {"mapped":true,"hidden":false,"floating":true,"fullscreen":0,"workspace":{"address":"0xb"}},
  {"mapped":true,"hidden":false,"floating":false,"fullscreen":0,"workspace":{"address":"0xs"}},
  {"mapped":true,"hidden":false,"floating":false,"fullscreen":0,"workspace":{"address":"0xz"}}]' <<'FINE'
[{"name":"DP-1","activeWorkspace":{"address":"0xa"},"specialWorkspace":{"address":""}},
 {"name":"HDMI-A-1","activeWorkspace":{"address":"0xb"},"specialWorkspace":{"address":""}},
 {"name":"DP-3","activeWorkspace":{"address":"0xc"},"specialWorkspace":{"address":""}},
 {"name":"DP-2","activeWorkspace":{"address":"0xd"},"specialWorkspace":{"address":"0xs"}}]
FINE
)
atteso="USR1 DP-1
USR2 HDMI-A-1
USR2 DP-3
USR1 DP-2"
[ "$risultato" = "$atteso" ] || { echo "coperti.jq sbagliato:"; echo "$risultato"; exit 1; }
echo "monitor coperti dalle finestre: ok"
echo "== Script"
# compila i comandi scritti qui (aggiorna-sistema, dock, applica...): controlla anche
# lo script con shellcheck
utente=$(nix eval --raw --impure --expr '(import ./impostazioni.nix).utente')
nix build --no-link --impure --expr "
  let hm = (builtins.getFlake \"git+file://$(pwd)\").nixosConfigurations.$host.config.home-manager.users.$utente;
      l = builtins.filter (p: builtins.elem (p.name or \"\") [ \"aggiorna-sistema\" \"promemoria-aggiornamenti\" \"dock\" \"statistiche\" \"luminosita\" \"applica\" \"cerca-app\" \"salva-config\" ]) hm.home.packages;
  in assert builtins.length l == 8; l"
echo "aggiorna-sistema, promemoria-aggiornamenti, dock, statistiche, luminosita, applica, cerca-app, salva-config"
echo "tutto a posto"
