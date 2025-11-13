{
  inputs,
  lib,
  config,
  ...
}: let
  moduleName = "impermanence";

  cfg = config.modules.impermanence;
in {
  config = lib.mkIf config.modules.${moduleName}.enable {
    environment.persistence.${cfg.persistentSubvolume} = {
      hideMounts = true |> lib.mkDefault;

      directories = [
        #"/var/lib/bluetooth" # bluetooth pairings
        "/var/lib/nixos" # nixos state
        #"/var/log"
        "/var/lib/systemd/coredump" # systemd crash dumps
        "/var/lib/systemd/timers" # systemd timers
        #"/var/db/sudo"
      ];

      files = [
        "/etc/machine-id"
      ];
    };

    # anything beyond this shouldn't be edited, unless you know what you're doing
    fileSystems = {
      "/nix".neededForBoot = true;
      ${cfg.persistentSubvolume}.neededForBoot = true;
    };

    boot.initrd.postDeviceCommands = lib.mkAfter ''
      if [[ ! -b ${cfg.rootPartition} ]]; then
        echo "FATAL: The root partition device '${cfg.rootPartition}' does not exist!"
        echo "This can happen if you changed the 'rootPartition' option after installation or if the disk is not connected."
        echo "Action required: Correct the 'rootPartition' option or ensure the disk is available."
        exit 1
      fi

      mkdir -p /mnt
      mount ${cfg.rootPartition} /mnt

      if [[ ! -d /mnt${cfg.rootSubvolume} ]]; then
        echo "FATAL: The root subvolume '${cfg.rootSubvolume}' does not exist on disk!"
        echo "This can happen if you changed the 'rootSubvolume' option after installation."
        echo "Action required: Manually rename the subvolume on disk or reinstall."
        exit 1
      fi
      if [[ ! -d /mnt${cfg.snapshotsSubvolume} ]]; then
        echo "FATAL: The snapshots subvolume '${cfg.snapshotsSubvolume}' does not exist on disk!"
        echo "This can happen if you changed the 'snapshotsSubvolume' option after installation."
        echo "Action required: Manually create or rename the subvolume on disk."
        exit 1
      fi
      if [[ ! -d /mnt${cfg.persistentSubvolume} ]]; then
        echo "FATAL: The persistent subvolume '${cfg.persistentSubvolume}' does not exist on disk!"
        echo "This can happen if you changed the 'persistentSubvolume' option after installation."
        echo "Action required: Manually create or rename the subvolume on disk."
        exit 1
      fi

      timestamp=$(date --date="@$(stat -c %Y /mnt${cfg.rootSubvolume})" "+%Y-%m-%-d_%H:%M:%S")
      mv /mnt${cfg.rootSubvolume} "/mnt${cfg.snapshotsSubvolume}/$timestamp"

      delete_subvolume_recursively() {
          IFS=$'\n'

          for i in $(btrfs subvolume list -o "$1" | cut -f 9- -d ' '); do
              delete_subvolume_recursively "/mnt/$i"
          done

          btrfs subvolume delete "$1"
      }

      for i in $(find /mnt${cfg.snapshotsSubvolume}/ -maxdepth 1 -mtime +30); do
          delete_subvolume_recursively "$i"
      done

      btrfs subvolume create /mnt${cfg.rootSubvolume}
      umount /mnt
    '';
  };

  options.modules.${moduleName} = {
    enable = lib.mkEnableOption "${moduleName} module";

    rootPartition = lib.mkOption {
      type = lib.types.str;
      description = "The root partition";
    };

    rootSubvolume = lib.mkOption {
      type = lib.types.str;
      default = "/root";
      description = "The absolute path of the ephemeral root subvolume.";
    };

    snapshotsSubvolume = lib.mkOption {
      type = lib.types.str;
      description = "The absolute path of the subvolume containing snapshots";
    };

    persistentSubvolume = lib.mkOption {
      type = lib.types.str;
      description = "The absolute path of the persistent subvolume";
    };
  };

  imports = [inputs.impermanence.nixosModules.impermanence];
}
