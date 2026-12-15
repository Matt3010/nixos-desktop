{ pkgs, lib, ... }:

# Browser
{
  home.packages = with pkgs; [
    # usa il portachiavi per le password salvate, e decodifica i video con
    # la scheda video (nvidia-vaapi-driver; la GTX 1060 non fa AV1)
    ((google-chrome.override {
      commandLineArgs = lib.concatStringsSep " " [
        "--password-store=gnome-libsecret"
        # un solo --enable-features vale (l'ultimo): qui anche quello che
        # mette già nixpkgs per Wayland (WaylandWindowDecorations)
        "--enable-features=WaylandWindowDecorations,AcceleratedVideoDecodeLinuxGL,AcceleratedVideoDecodeLinuxZeroCopyGL,VaapiOnNvidiaGPUs,VaapiIgnoreDriverChecks"
      ];
    }).overrideAttrs (vecchio: {
      # nvidia-vaapi-driver 0.0.18 fa crashare Chrome sui video piccoli
      # (anteprime); corretto nella 0.0.19. Si toglie quando arriva.
      postFixup = (vecchio.postFixup or "") + ''
        wrapProgram $out/bin/google-chrome-stable --set NVD_SINGLE_BUFFER 1
      '';
    }))
  ];
}
