{ ... }:

{
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;

    # Cuffie USB: appena collegate diventano l'uscita audio (priorità più
    # alta di tutte); staccate, si torna all'uscita di prima. Se scegli a
    # mano un'altra uscita (pavucontrol), WirePlumber ricorda la tua scelta.
    wireplumber.extraConfig."50-cuffie-usb" = {
      "monitor.alsa.rules" = [
        {
          matches = [ { "node.name" = "~alsa_output.usb-.*"; } ];
          actions.update-props = {
            "priority.session" = 2000;
            "priority.driver" = 2000;
          };
        }
      ];
    };
  };
}
