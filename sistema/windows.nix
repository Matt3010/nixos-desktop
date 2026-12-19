{ imp, ... }:

# NixOS non mostra e non apre mai il disco di Windows né la parte NTFS
# dell'HDD: così non può rovinarli nemmeno se Windows è "mezzo spento"
# (avvio rapido). Le chiavette NTFS invece si usano normalmente.
{
  boot.supportedFilesystems = [ "ntfs" ];
  services.udisks2.enable = true;

  # Disco di Windows: nascosto tutto; HDD: tutto tranne la partizione "dati"
  services.udev.extraRules = ''
    ENV{ID_SERIAL_SHORT}=="${imp.discoWindows}", ENV{UDISKS_IGNORE}="1"
    ENV{ID_SERIAL_SHORT}=="${imp.discoHdd}", ENV{ID_FS_LABEL}!="${imp.hdd.dati}", ENV{UDISKS_IGNORE}="1"
  '';
}
