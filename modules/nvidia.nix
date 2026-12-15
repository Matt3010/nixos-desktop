{ config, ... }:

{
  # Driver NVIDIA per GTX 1060 (generazione Pascal)
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true; # serve a Steam e ai giochi a 32 bit
  };

  hardware.nvidia = {
    modesetting.enable = true; # obbligatorio per Hyprland
    # salva la memoria video in sospensione: al risveglio la grafica è intatta
    powerManagement.enable = true;
    open = false; # i moduli "open" funzionano solo da RTX 20xx in su
    nvidiaSettings = true;
    # Le schede GTX 10xx sono supportate fino al ramo 580
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
  };
}
