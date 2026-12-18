{ imp, ... }:

# Git e chiave SSH
# Prima volta: crea la chiave con  ssh-keygen -t ed25519 -C "<la tua email>"
# e incolla ~/.ssh/id_ed25519.pub su GitHub (Settings → SSH and GPG keys).
# La passphrase si chiede una volta sola per sessione: poi resta sbloccata.
{
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = imp.nomeCompleto;
        email = imp.email;
      };
      init.defaultBranch = "main";
      pull.rebase = false;
      push.autoSetupRemote = true;
    };
  };

  # Tiene sbloccata la chiave SSH dopo il primo uso
  services.ssh-agent.enable = true;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      AddKeysToAgent = "yes";
    };
  };
}
