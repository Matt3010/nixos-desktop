# Ambienti di sviluppo: gli strumenti di un linguaggio, solo dove servono.
#
# Nella cartella di un progetto crea un file .envrc con una riga, per esempio
#   use flake ~/nixos-desktop#node
# poi lancia una volta  direnv allow : da quel momento l'ambiente si accende
# da solo quando entri nella cartella e si spegne quando esci.
# Senza .envrc:  nix develop ~/nixos-desktop#node
#
# Per aggiungere uno strumento a un ambiente aggiungilo alla sua lista.
{ pkgs, imp }:

let
  # SDK Android per le app Android (compileSdk 36, AGP 8.7 → build-tools 34)
  # con l'emulatore e le immagini: telefono Android 14, 15 e 16, Android TV 16
  # (androidenv scarica ogni tipo di immagine per ogni versione: ~6 GB).
  android = pkgs.androidenv.composeAndroidPackages {
    platformVersions = [ "34" "35" "36" ];
    buildToolsVersions = [ "34.0.0" "36.0.0" ];
    includeEmulator = true;
    includeSystemImages = true;
    systemImageTypes = [ "google_apis" "android-tv" ];
    abiVersions = [ "x86_64" ];
    includeCmake = false;
  };
  sdk = "${android.androidsdk}/libexec/android-sdk";

  # Variabili per Gradle, Android Studio e Flutter
  variabiliAndroid = {
    ANDROID_HOME = sdk;
    ANDROID_SDK_ROOT = sdk;
    JAVA_HOME = pkgs.jdk17.home;
    # emulatori (6-10 GB l'uno) sull'HDD, non sull'SSD
    ANDROID_AVD_HOME = "${imp.posti.android}/avd"; # emulatori: impostazioni.nix, posti
    # aapt2 scaricato da Gradle non gira su NixOS: usa quello dell'SDK
    GRADLE_OPTS = "-Dorg.gradle.project.android.aapt2FromMavenOverride=${sdk}/build-tools/34.0.0/aapt2";
  };
in
{
  # TypeScript, Svelte, Vite
  node = pkgs.mkShell {
    packages = with pkgs; [ nodejs_24 pnpm yarn ];
  };

  # Rust, con cargo-mutants per i test di mutazione
  rust = pkgs.mkShell {
    packages = with pkgs; [
      rustc
      cargo
      clippy
      rustfmt
      rust-analyzer
      cargo-mutants
      pkg-config
      openssl
    ];
    RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
  };

  # Kotlin e app Android: JDK 17, SDK, emulatore, adb
  android = pkgs.mkShell ({
    packages = [ pkgs.jdk17 android.androidsdk ];
  } // variabiliAndroid);

  go = pkgs.mkShell {
    packages = with pkgs; [ go gopls ];
  };

  # Python con uv; uv usa il Python di Nix invece di scaricarne uno
  python = pkgs.mkShell {
    packages = with pkgs; [ python3 uv ];
    UV_PYTHON = "${pkgs.python3}/bin/python3";
    UV_PYTHON_DOWNLOADS = "never";
  };

  # Flutter e Dart, con l'SDK Android per le app
  flutter = pkgs.mkShell ({
    packages = [ pkgs.flutter pkgs.jdk17 android.androidsdk ];
  } // variabiliAndroid);

  # PHP 8.4 con Composer, e Node per Vite
  laravel = pkgs.mkShell {
    packages = with pkgs; [ php84 php84Packages.composer nodejs_24 ];
  };
}
