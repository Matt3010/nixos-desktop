{ ... }:

# Swap compresso in RAM: quando la memoria si riempie il sistema
# comprime invece di rallentare o bloccarsi
{
  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };
}
