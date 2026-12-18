{ pkgs, ... }:

# Logitech G502: DPI, tasti laterali e luci RGB con Piper
# (Piper usa il servizio ratbagd, che parla con il mouse)
{
  services.ratbagd.enable = true;
  environment.systemPackages = [ pkgs.piper ];
}
