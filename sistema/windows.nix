{ imp, ... }:

# Windows e NixOS non condividono dischi: NixOS non mostra e non apre mai
# il disco di Windows (Kingston) né la parte NTFS dell'HDD (A:). Così non
# può rovinarli nemmeno se Windows è "mezzo spento" (avvio rapido).
# Per passare file tra i due: chiavetta, cloud o GitHub.
# Le chiavette NTFS invece si leggono e scrivono normalmente.
{
  boot.supportedFilesystems = [ "ntfs" ];
  services.udisks2.enable = true;

  # Due regole, una per disco (i numeri di serie sono in impostazioni.nix):
  #   1. il disco con il seriale di Windows: nascosto tutto
  #   2. l'HDD: nascosto tutto quello che NON ha l'etichetta "dati"
  services.udev.extraRules = ''
    ENV{ID_SERIAL_SHORT}=="${imp.discoWindows}", ENV{UDISKS_IGNORE}="1"
    ENV{ID_SERIAL_SHORT}=="${imp.discoHdd}", ENV{ID_FS_LABEL}!="${imp.hdd.dati}", ENV{UDISKS_IGNORE}="1"
  '';
}
