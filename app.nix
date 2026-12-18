{ pkgs, lib, unstable, imp, ... }:

# ===================================================================
#  I PROGRAMMI
# ===================================================================
#  Aggiungere un programma:
#    1. trova il suo nome esatto:   cerca-app gimp
#    2. scrivilo in una delle liste qui sotto (una riga, dove vuoi)
#    3. installa:                   applica
#  Togliere un programma: cancella la sua riga e lancia  applica.
#
#  Se cerca-app non lo trova tra i pacchetti ma su Flathub, va nella lista
#  "flathub" in fondo. Le AppImage invece si scaricano e si aprono e basta
#  (README, "Come fare per").
#
#  Icona nel dock:          lista "dock", qui in fondo
#  Scorciatoia da tastiera: desktop/hyprland/70-scorciatoie.lua
# ===================================================================

let
  nvidia = lib.hasPrefix "nvidia" imp.schedaVideo;

  # Chrome: usa il portachiavi per le password salvate, e decodifica i
  # video con la scheda video (impostazioni.nix, schedaVideo; con NVIDIA
  # tramite nvidia-vaapi-driver; la GTX 1060 non fa AV1)
  chrome = (pkgs.google-chrome.override {
    commandLineArgs = lib.concatStringsSep " " [
      "--password-store=gnome-libsecret"
      # un solo --enable-features vale (l'ultimo): qui anche quello che
      # mette già nixpkgs per Wayland (WaylandWindowDecorations)
      ("--enable-features=WaylandWindowDecorations,AcceleratedVideoDecodeLinuxGL,AcceleratedVideoDecodeLinuxZeroCopyGL"
        + lib.optionalString nvidia ",VaapiOnNvidiaGPUs,VaapiIgnoreDriverChecks")
    ];
  }).overrideAttrs (vecchio: {
    # nvidia-vaapi-driver 0.0.18 fa crashare Chrome sui video piccoli
    # (anteprime); corretto nella 0.0.19. Si toglie quando arriva.
    postFixup = (vecchio.postFixup or "") + lib.optionalString nvidia ''
      wrapProgram $out/bin/google-chrome-stable --set NVD_SINGLE_BUFFER 1
    '';
  });

  # VS Code: usa il portachiavi per l'accesso a GitHub e Settings Sync
  vscode = pkgs.vscode.override {
    commandLineArgs = "--password-store=gnome-libsecret";
  };
in
{
  home-manager.users.${imp.utente} = {
    home.packages = with pkgs; [
      # --- Internet ---
      chrome

      # --- Comunicazione ---
      discord
      zapzap # WhatsApp

      # --- Musica e video ---
      spotify
      vlc

      # --- Sviluppo ---
      vscode
      bruno # test delle API, alternativa open source a Postman
      sublime-merge # client Git, il più simile a Fork (che non esiste per Linux)
      android-tools # adb: Fire Stick ed emulatori
      unstable.claude-code # da unstable: resta sempre aggiornato

      # --- Per aprire i file con un doppio clic ---
      loupe # immagini
      papers # PDF
      file-roller # archivi zip, rar, 7z, tar

      # --- Utilità ---
      nautilus # file manager
      nwg-displays # disposizione dei monitor
      pavucontrol # volume
      btop # monitor di sistema
      wl-clipboard # appunti
    ];

    # --- Programma che apre ogni tipo di file ---
    # a sinistra il tipo di file, a destra il nome del suo file .desktop
    # (per trovarlo: ls /etc/profiles/per-user/$USER/share/applications)
    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "image/png" = "org.gnome.Loupe.desktop";
        "image/jpeg" = "org.gnome.Loupe.desktop";
        "image/gif" = "org.gnome.Loupe.desktop";
        "image/webp" = "org.gnome.Loupe.desktop";
        "image/svg+xml" = "org.gnome.Loupe.desktop";
        "application/pdf" = "org.gnome.Papers.desktop";
        "application/zip" = "org.gnome.FileRoller.desktop";
        "application/x-7z-compressed" = "org.gnome.FileRoller.desktop";
        "application/vnd.rar" = "org.gnome.FileRoller.desktop";
        "application/x-tar" = "org.gnome.FileRoller.desktop";
        "application/gzip" = "org.gnome.FileRoller.desktop";
        "inode/directory" = "org.gnome.Nautilus.desktop";
        "text/html" = "google-chrome.desktop";
        "x-scheme-handler/http" = "google-chrome.desktop";
        "x-scheme-handler/https" = "google-chrome.desktop";
      };
    };
  };

  # --- Programmi che hanno anche una parte di sistema ---
  # Steam: i giochi vanno in impostazioni.nix → posti.giochi (sull'HDD).
  # GameMode e la pausa dello sfondo mentre giochi: sistema/giochi.nix
  programs.steam.enable = true;
  # Docker: sviluppo/docker.nix

  # --- Il dock (al centro della barra), da sinistra a destra ---
  # nome:    quello che compare passando col mouse
  # simbolo: si copia da https://www.nerdfonts.com/cheat-sheet (cerca il nome)
  # comando: quello che apre il programma; se non è installato l'icona non c'è
  # classe:  solo se diversa dal comando: come Hyprland chiama le sue
  #          finestre (aprilo e lancia  hyprctl clients | grep class )
  app.dock = [
    { nome = "Terminale"; simbolo = "󰆍"; comando = "kitty"; }
    { nome = "File"; simbolo = "󰉋"; comando = "nautilus"; classe = "org.gnome.Nautilus"; }
    { nome = "Google Chrome"; simbolo = "󰊯"; comando = "google-chrome-stable"; classe = "google-chrome"; }
    { nome = "Visual Studio Code"; simbolo = "󰨞"; comando = "code"; }
    { nome = "Discord"; simbolo = "󰙯"; comando = "discord"; }
    { nome = "Spotify"; simbolo = "󰓇"; comando = "spotify"; }
    { nome = "Steam"; simbolo = "󰓓"; comando = "steam"; }
  ];

  # --- Da Flathub (solo se non c'è tra i pacchetti) ---
  # il nome è quello che mostra cerca-app, es. "com.obsproject.Studio".
  # Si installano da soli; togliendoli dalla lista restano installati:
  # per disinstallarli  flatpak uninstall <nome>
  app.flathub = [
  ];
}
