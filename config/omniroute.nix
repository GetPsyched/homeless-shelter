{
  config,
  inputs,
  ...
}: {
  users.users.omniroute = {
    group = config.users.groups.omniroute.name;
    isNormalUser = true;
    linger = true;
  };
  users.groups.omniroute = {};

  hjem.users.omniroute.rum.programs.omniroute = {
    enable = true;
    environment = {
      DATA_DIR = "${config.hjem.users.omniroute.xdg.data.directory}/omniroute";
      OMNIROUTE_PROVIDER_ENV_KEYS = "true";
    };
    environmentFiles = [config.age.secrets.omniroute.path];
  };

  environment.persistence."/persist".users.omniroute.directories = [".local/share/omniroute"];

  services.restic.backups.omniroute = {
    initialize = true;
    environmentFile = config.age.secrets.restic-env.path;
    repository = "s3:https://s3.eu-west-par.io.cloud.ovh.net/young-de-broglie/backups/services/omniroute";
    passwordFile = config.age.secrets.restic-pass.path;
    paths = [config.hjem.users.omniroute.rum.programs.omniroute.environment.DATA_DIR];
    exclude = [
      "${config.hjem.users.omniroute.rum.programs.omniroute.environment.DATA_DIR}/cache"
    ];
  };

  age.secrets.omniroute = {
    file = "${inputs.self}/secrets/omniroute.age";
    owner = config.users.users.omniroute.name;
  };
  age.secrets.restic-env.file = "${inputs.self}/secrets/restic/env.age";
  age.secrets.restic-pass = {
    file = "${inputs.self}/secrets/restic/pass.age";
    owner = config.services.restic.backups.omniroute.user;
  };
}
