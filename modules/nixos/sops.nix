{ config, ... }:
{
  sops = {
    defaultSopsFile = ../../secrets/secrets.yaml;
    defaultSopsFormat = "yaml";
    age.sshKeyPaths = [ "/persist/etc/ssh/ssh_host_ed25519_key" ];
    secrets = {
      dominik-password.neededForUsers = true;
      borg-repo-passphrase = { };
      borg-ssh-pass = { };
      smb-wolkestahl-pass = { };
      smb-truenas-pass = { };
    };

    templates = {
      "smb-wolkestahl-creds" = {
        owner = "root";
        mode = "0400";
        content = ''
          username=dominik
          password=${config.sops.placeholder.smb-wolkestahl-pass}
        '';
      };
      "smb-truenas-creds" = {
        owner = "root";
        mode = "0400";
        content = ''
          username=dominik
          password=${config.sops.placeholder.smb-truenas-pass}
        '';
      };
    };
  };
}
