{ config, ... }:

{
  # Driver NVIDIA per GTX 1060 (generazione Pascal)
  services.xserver.videoDrivers = [ "nvidia" ];

  # Il pezzo del driver per Wayland (nvidia_drm): NixOS lo carica da solo
  # solo con X11, che qui non c'è. Senza, Hyprland non trova la scheda.
  boot.kernelModules = [ "nvidia" "nvidia_modeset" "nvidia_drm" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true; # serve a Steam e ai giochi a 32 bit
  };

  hardware.nvidia = {
    modesetting.enable = true; # obbligatorio per Hyprland
    # salva la memoria video in sospensione: al risveglio la grafica è intatta
    powerManagement.enable = true;
    open = false; # i moduli "open" funzionano solo da RTX 20xx in su
    nvidiaSettings = false; # l'app è per X11
    gsp.enable = false; # firmware solo per RTX 20xx in su
    # Le schede GTX 10xx sono supportate fino al ramo 580
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
  };

  # Per tutte le app, anche quelle aperte dalla ricerca, dalla barra o da
  # un servizio (non solo da Hyprland): decodifica video con la GPU
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
  };
}
