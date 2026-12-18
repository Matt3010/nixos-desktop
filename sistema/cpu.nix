{ lib, imp, ... }:

# Processore (impostazioni.nix, processore): oggi un Ryzen 7 5800X
# - amd-pstate "active" (solo AMD): è la CPU stessa a scegliere la
#   frequenza, più in fretta del metodo classico; sale subito quando serve
#   e scende a riposo (serve "CPPC" attivo nel BIOS, di solito lo è già).
#   Sui processori Intel lo fa già da solo il kernel (intel_pstate).
# - power-profiles-daemon: profili Bilanciato / Prestazioni / Risparmio,
#   cambiabili con  powerprofilesctl set performance  (predefinito: bilanciato)
# - microcodice aggiornato: correzioni di stabilità e sicurezza della CPU
let
  amd = imp.processore == "amd";
in
{
  assertions = [{
    assertion = lib.elem imp.processore [ "amd" "intel" ];
    message = "impostazioni.nix: processore deve essere amd o intel (ora è \"${imp.processore}\")";
  }];

  boot.kernelParams = lib.mkIf amd [ "amd_pstate=active" ];
  services.power-profiles-daemon.enable = true;
  hardware.cpu.amd.updateMicrocode = amd;
  hardware.cpu.intel.updateMicrocode = !amd;
}
