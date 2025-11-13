{
  inputs,
  lib,
  config,
  ...
}: let
  moduleName = "networkmanager";
in {
  config = lib.mkIf config.modules.network.${moduleName}.enable {
    networking.networkmanager = {
      enable = true |> lib.mkForce;

      wifi.macAddress = "random" |> lib.mkDefault;
      ethernet.macAddress = "random" |> lib.mkDefault;
    };

    # Persist network connections if impermanence is enabled
    environment.persistence.${config.modules.impermanence.persistentSubvolume}.directories = lib.mkIf config.modules.impermanence.enable [
      "/etc/NetworkManager/system-connections"
    ];
  };

  options.modules.network.${moduleName}.enable = lib.mkEnableOption "${moduleName} module";
}
