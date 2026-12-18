{ imp, ... }:

# Lingua, tastiera e fuso orario: i valori sono in impostazioni.nix.
{
  time.timeZone = imp.fusoOrario;
  i18n.defaultLocale = imp.lingua;
  console.keyMap = imp.tastiera;
}
