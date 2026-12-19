{ lib, imp, ... }:

# Processore (impostazioni.nix, processore).
# amd-pstate "active": la CPU sceglie da sola la frequenza (serve "CPPC"
# attivo nel BIOS); su Intel il kernel lo fa già da solo (intel_pstate).
# Profilo energetico:  powerprofilesctl set performance  (predefinito: bilanciato)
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
