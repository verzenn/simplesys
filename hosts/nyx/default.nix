{
  imports = [
    ./hardware.nix
    ./disks.nix
  ];

  modules = {
    impermanence.enable = true;
    boot.grub.enable = true;
    network.networkmanager.enable = true;
  };
}
