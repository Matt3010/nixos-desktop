{ ... }:

# Moduli di sistema: ogni file è una parte del PC
{
  imports = [
    ./hyprland.nix
    ./login.nix
    ./audio.nix
    ./bluetooth.nix
    ./mouse.nix
    ./font.nix
    ./memoria.nix
    ./priorita.nix
    ./portachiavi.nix
    ./cpu.nix
    ./nvidia.nix
    ./giochi.nix
    ./sviluppo.nix
    ./appimage.nix
    ./flatpak.nix
    ./windows.nix
    ./hdd.nix
    ./salute-dischi.nix
    ./led.nix
  ];
}
