{ imp, ... }:

{
  # Docker (l'utente è già nel gruppo "docker", niente sudo).
  # Include già "docker compose".
  virtualisation.docker = {
    enable = true;
    # Immagini e volumi sull'HDD, non sull'SSD (impostazioni.nix, posti.docker)
    daemon.settings = {
      data-root = imp.posti.docker;
      # Le porte dei container si aprono solo sul PC. Attenzione: scrivere
      # "0.0.0.0:8000:8000" nel docker-compose.yml le aprirebbe a tutti
      # anche col firewall chiuso (Docker lo scavalca): non farlo.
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
  systemd.services.docker.unitConfig.RequiresMountsFor = [ imp.posti.docker ];

  # Nessuna porta aperta verso la rete: i server di sviluppo si aprono solo
  # dal PC (http://localhost:8000). Per provarne uno dal telefono, togli il
  # # dalla riga qui sotto e applica; il server deve ascoltare su tutta la
  # rete (es. npm run dev -- --host --port 8000), dal telefono
  # http://<IP del PC>:8000. Poi rimetti il #.
  # networking.firewall.allowedTCPPorts = [ 8000 ];

  # Permette di eseguire programmi scaricati da internet e compilati per
  # Linux "normale" (es. estensioni di VS Code, strumenti scaricati da npm)
  programs.nix-ld.enable = true;
}
