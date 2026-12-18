{ ... }:

# Ryzen 7 5800X
# - amd-pstate "active": è la CPU stessa a scegliere la frequenza, più in
#   fretta del metodo classico; sale subito quando serve e scende a riposo.
#   (Serve "CPPC" attivo nel BIOS, di solito lo è già.)
# - power-profiles-daemon: profili Bilanciato / Prestazioni / Risparmio,
#   cambiabili con  powerprofilesctl set performance  (predefinito: bilanciato)
# - microcodice AMD aggiornato: correzioni di stabilità e sicurezza della CPU
{
  boot.kernelParams = [ "amd_pstate=active" ];
  services.power-profiles-daemon.enable = true;
  hardware.cpu.amd.updateMicrocode = true;
}
