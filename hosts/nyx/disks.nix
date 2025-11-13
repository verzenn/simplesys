# WARNING: THIS SHOULDN'T BE EDITED AFTER INITIAL INSTALLATION
# YOU'D HAVE TO MANUALLY EDIT THE PARTITIONS AND THEN CHANGE THIS CONFIGURATION ACCORDINGLY
{
  inputs,
  lib,
  config,
  ...
}: let
  # ls -l /dev/disk/by-id | grep <disk-label>
  device = "/dev/disk/by-id/nvme-CT1000P2SSD8_2130E5BB2322";

  cfg = config.modules.impermanence;
in {
  modules.impermanence = {
    rootPartition = "${device}-part2";

    rootSubvolume = "/root";
    snapshotsSubvolume = "/snapshots";
    persistentSubvolume = "/persistent";
  };

  disko.devices = {
    disk.main = {
      inherit device;
      type = "disk";

      content = {
        type = "gpt";

        partitions = {
          esp = {
            name = "esp";
            type = "EF00";

            start = "1M";
            size = "1G";

            priority = 1;

            content = {
              type = "filesystem";
              format = "vfat";

              extraArgs = ["-nBOOT"];

              mountpoint = "/boot";
              mountOptions = ["umask=0077"];
            };
          };

          root = {
            start = "1025MiB";
            end = "-16G";

            priority = 2;

            content = {
              type = "btrfs";

              extraArgs = ["-f" "-LNIXOS"];

              subvolumes = {
                # /root
                ${cfg.rootSubvolume} = {
                  mountpoint = "/";
                  mountOptions = ["compress=zstd" "noatime"];
                };
                # /snapshots
                ${cfg.snapshotsSubvolume} = {
                  mountpoint = cfg.snapshotsSubvolume;
                  mountOptions = ["compress=zstd" "noatime"];
                };
                # /persistent
                ${cfg.persistentSubvolume} = {
                  mountpoint = cfg.persistentSubvolume;
                  mountOptions = ["compress=zstd" "noatime"];
                };
                "/nix" = {
                  mountpoint = "/nix";
                  mountOptions = ["compress=zstd" "noatime"];
                };
                "/log" = {
                  mountpoint = "/var/log";
                  mountOptions = ["compress=zstd" "noatime"];
                };
                # keep unless you're a masochist
                "/home" = {
                  mountpoint = "/home";
                  mountOptions = ["compress=zstd" "noatime"];
                };
              };
            };
          };

          swap = {
            name = "swap";
            type = "8200";

            start = "-16G";
            size = "16G";

            priority = 3;

            content = {
              type = "swap";

              resumeDevice = true;
              discardPolicy = "once";

              extraArgs = ["-LSWAP"];
            };
          };
        };
      };
    };
  };

  imports = [inputs.disko.nixosModules.disko];
}
