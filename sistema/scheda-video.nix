{ config, lib, pkgs, imp, ... }:

# Scheda video: il driver giusto per quella scritta in impostazioni.nix
# (schedaVideo). Oggi una GTX 1060.
#   nvidia-gtx10  GTX 9xx e 10xx: driver NVIDIA del ramo 580, l'ultimo per loro
#   nvidia        RTX 20xx e successive: driver NVIDIA attuale, moduli "open"
#   amd / intel   driver già nel kernel, non serve installare nulla
let
  scheda = imp.schedaVideo;
  nvidia = lib.hasPrefix "nvidia" scheda;
  vecchia = scheda == "nvidia-gtx10";
in
{
  config = lib.mkMerge [
    {
      assertions = [{
        assertion = lib.elem scheda [ "nvidia-gtx10" "nvidia" "amd" "intel" ];
        message = "impostazioni.nix: schedaVideo deve essere nvidia-gtx10, nvidia, amd o intel (ora è \"${scheda}\")";
      }];

      hardware.graphics = {
        enable = true;
        enable32Bit = true; # serve ai giochi e ai programmi a 32 bit
      };
    }

    (lib.mkIf nvidia {
      services.xserver.videoDrivers = [ "nvidia" ];

      # Il pezzo del driver per Wayland (nvidia_drm): NixOS lo carica da solo
      # solo con X11, che qui non c'è. Senza, Hyprland non trova la scheda.
      boot.kernelModules = [ "nvidia" "nvidia_modeset" "nvidia_drm" ];

      hardware.nvidia = {
        modesetting.enable = true; # obbligatorio per Hyprland
        # salva la memoria video in sospensione: al risveglio la grafica è intatta
        powerManagement.enable = true;
        open = !vecchia; # i moduli "open" funzionano solo da RTX 20xx in su
        nvidiaSettings = false; # l'app è per X11
        gsp.enable = !vecchia; # firmware solo per RTX 20xx in su
        # le schede GTX 10xx sono supportate fino al ramo 580
        package = with config.boot.kernelPackages.nvidiaPackages; if vecchia then legacy_580 else stable;
      };

      # Per tutte le app, anche quelle aperte dalla ricerca, dalla barra o da
      # un servizio (non solo da Hyprland): decodifica video con la GPU
      environment.sessionVariables = {
        LIBVA_DRIVER_NAME = "nvidia";
        __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      };
    })

    # Intel: la decodifica dei video con la scheda video
    (lib.mkIf (scheda == "intel") {
      hardware.graphics.extraPackages = [ pkgs.intel-media-driver ];
    })
  ];
}
