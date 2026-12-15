{ ... }:

{
  # Docker (l'utente è già nel gruppo "docker", niente sudo).
  # Include già "docker compose".
  virtualisation.docker = {
    enable = true;
    # Immagini e volumi sulla parte Linux dell'HDD, non sull'SSD
    daemon.settings.data-root = "/mnt/dati/docker";
    # Ogni settimana toglie da solo container fermi, immagini non usate e
    # cache di compilazione (i volumi, cioè i dati, restano)
    autoPrune = {
      enable = true;
      dates = "weekly";
      flags = [ "--all" ];
    };
  };
  # Docker parte solo con l'HDD montato: altrimenti scriverebbe sull'SSD
  systemd.services.docker.unitConfig.RequiresMountsFor = [ "/mnt/dati" ];

  # Permette di eseguire programmi scaricati da internet e compilati per
  # Linux "normale" (es. estensioni di VS Code, strumenti scaricati da npm)
  programs.nix-ld.enable = true;
}
