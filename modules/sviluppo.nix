{ ... }:

{
  # Docker (l'utente è già nel gruppo "docker", niente sudo).
  # Include già "docker compose".
  virtualisation.docker = {
    enable = true;
    # Immagini e volumi sulla parte Linux dell'HDD, non sull'SSD
    daemon.settings = {
      data-root = "/mnt/dati/docker";
      # Le porte dei container si aprono solo sul PC. Per vederne una anche
      # dal telefono (rete di casa), nel docker-compose.yml scrivi
      # "0.0.0.0:8000:8000" invece di "8000:8000"; il database lascialo così.
      ip = "127.0.0.1";
    };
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

  # Porte da 8000 a 8100 aperte alla rete di casa (non a Internet), per
  # provare dal telefono i server di sviluppo lanciati senza Docker. Il
  # server deve ascoltare su tutta la rete, es.:
  #   npm run dev -- --host --port 8000
  #   php artisan serve --host=0.0.0.0 --port=8000
  # Dal telefono: http://<IP del PC>:8000
  networking.firewall.allowedTCPPortRanges = [{ from = 8000; to = 8100; }];

  # Permette di eseguire programmi scaricati da internet e compilati per
  # Linux "normale" (es. estensioni di VS Code, strumenti scaricati da npm)
  programs.nix-ld.enable = true;
}
