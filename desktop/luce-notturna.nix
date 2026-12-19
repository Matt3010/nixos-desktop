{ imp, ... }:

# Luce notturna (hyprsunset): accesa o spenta, e quanto calda, si decide in
# impostazioni.nix (luceNotturna).
{
  services.hyprsunset = {
    enable = imp.luceNotturna.accesa;
    settings.profile = [
      {
        time = "00:00";
        temperature = imp.luceNotturna.temperatura;
      }
    ];
  };
}
