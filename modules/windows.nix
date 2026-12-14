{ ... }:

# Lettura e scrittura del disco di Windows (NTFS)
# Se il disco risulta in sola lettura: su Windows disattiva "Avvio rapido"
# (Pannello di controllo > Opzioni risparmio energia > Specifica comportamento
# pulsanti di alimentazione), altrimenti Windows lascia il disco "bloccato".
{
  boot.supportedFilesystems = [ "ntfs" ];
  services.udisks2.enable = true;
}
