{
  imports = [
    ./hardware.nix
    ./disks.nix
  ];

  modules = {
    impermanence = {
      enable = true;

      # WARNING: INSTALL-TIME CONSTANTS - Do not change after installation without manual disk operations.
      rootSubvolume = "/root";
      snapshotsSubvolume = "/snapshots";
      persistentSubvolume = "/persistent";
    };

    boot.grub.enable = true;
    network.networkmanager.enable = true;
  };
}
