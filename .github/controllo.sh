#!/usr/bin/env bash
# Controllo della configurazione, usato da GitHub (controllo.yml e
# aggiornamento.yml): verifica che il sistema e gli ambienti di sviluppo si
# valutino senza errori e che i file Lua di Hyprland siano scritti bene.
set -euo pipefail

host=$(nix eval --raw --impure --expr '(import ./impostazioni.nix).hostname')

# Prima dell'installazione il repository non ha ancora la configurazione
# hardware del PC: ne usa una d'esempio solo per il controllo.
hw="hosts/$host/hardware-configuration.nix"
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
nix shell --inputs-from . nixpkgs#lua5_5 -c sh -c 'for f in home/hyprland/*.lua; do luac -p "$f" || exit 1; done'

echo "== Sfondo a puntini"
# compila il comando (controlla anche lo script) e verifica lo shader di ogni tema
nix build --no-link --print-out-paths .#sfondo > /tmp/sfondo
sfondo="$(cat /tmp/sfondo)/bin/sfondo"
for tema in onde nuvole cerchi mappa plasma dune vortice aurora celle gocce casuale; do
  for stile in grana ordinato; do
    { echo "#version 100"; "$sfondo" shader "$tema" "$stile"; } > /tmp/sfondo.frag
    nix shell --inputs-from . nixpkgs#glslang -c glslangValidator /tmp/sfondo.frag >/dev/null \
      || { echo "shader $tema/$stile:"; nix shell --inputs-from . nixpkgs#glslang -c glslangValidator /tmp/sfondo.frag; exit 1; }
  done
done
echo "11 temi × 2 stili"
echo "tutto a posto"
