# Palette di colori del desktop. Quella in uso si sceglie in
# impostazioni.nix (palette = "...").
# Per crearne una nuova copia un blocco, cambia nome e valori (esadecimali
# senza #).
{
  monocromo = {
    sfondo = "161616"; # finestre, barra, menu
    sfondoScuro = "0f0f0f"; # barre del titolo
    superficie = "262626"; # elementi al passaggio del mouse
    bordo = "3a3a3a"; # bordi delle finestre inattive, separatori
    testo = "e0e0e0";
    testoTenue = "a0a0a0"; # statistiche, app aperte nel dock
    spento = "6f6f6f"; # elementi inattivi
    accento = "ffffff"; # finestra attiva, workspace attivo, app attiva
    rosso = "e06c75"; # spegnimento, valori critici
    giallo = "e5c07b"; # valori alti
    verde = "98c379";
    # pulsanti delle barre del titolo
    pulsanteChiudi = "f38ba8";
    pulsanteIngrandisci = "a6e3a1";
    pulsanteRiduci = "f9e2af";
    # colori del terminale (nero, rosso, verde, giallo, blu, magenta, ciano, bianco; poi le versioni chiare)
    terminale = [
      "161616" "c98a8a" "a3b59a" "cbbd8f" "9fb0c6" "b8a3bd" "9fbdbd" "c8c8c8"
      "4a4a4a" "d9a0a0" "b8c9ae" "dccfa3" "b4c3d6" "c9b6cd" "b4cfcf" "f0f0f0"
    ];
    salvaschermo = "white"; # colore della pioggia di Matrix (cmatrix)
    sfondoPredefinito = "nineish-dark-gray"; # sfondo NixOS di partenza
  };

  catppuccin = {
    sfondo = "1e1e2e";
    sfondoScuro = "181825";
    superficie = "313244";
    bordo = "45475a";
    testo = "cdd6f4";
    testoTenue = "a6adc8";
    spento = "6c7086";
    accento = "89b4fa";
    rosso = "f38ba8";
    giallo = "f9e2af";
    verde = "a6e3a1";
    pulsanteChiudi = "f38ba8";
    pulsanteIngrandisci = "a6e3a1";
    pulsanteRiduci = "f9e2af";
    terminale = [
      "45475a" "f38ba8" "a6e3a1" "f9e2af" "89b4fa" "f5c2e7" "94e2d5" "bac2de"
      "585b70" "f38ba8" "a6e3a1" "f9e2af" "89b4fa" "f5c2e7" "94e2d5" "a6adc8"
    ];
    salvaschermo = "green";
    sfondoPredefinito = "catppuccin-mocha";
  };
}
