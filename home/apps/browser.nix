{ pkgs, lib, ... }:

# Browser
{
  home.packages = with pkgs; [
    # usa il portachiavi per le password salvate, e decodifica i video con
    # la scheda video (nvidia-vaapi-driver; la GTX 1060 non fa AV1)
    (google-chrome.override {
      commandLineArgs = lib.concatStringsSep " " [
        "--password-store=gnome-libsecret"
        "--enable-features=AcceleratedVideoDecodeLinuxGL,AcceleratedVideoDecodeLinuxZeroCopyGL,VaapiOnNvidiaGPUs,VaapiIgnoreDriverChecks"
      ];
    })
  ];
}
