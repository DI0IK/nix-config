{ ... }: {
  services.syncthing = {
    enable = true;
    user = "dominik";
    group = "users";
    openDefaultPorts = true;
  };

  environment.persistence."/persist".directories = [
    {
      directory = "/var/lib/syncthing";
      user = "dominik";
      group = "users";
    }
  ];
}
