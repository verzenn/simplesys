{
  hostname,
  host,
  inputs,
  pkgs,
  lib,
  ...
}: {
  imports = [
    # import automatically later i guess
    ../modules/system/impermanence.nix
    ../modules/system/boot/grub.nix
    ../modules/system/network/networkmanager.nix

    ./${hostname}
  ];

  users.defaultUserShell = pkgs.zsh |> lib.mkOverride 999;
  programs.zsh.enable = true |> lib.mkDefault;

  # TODO NOT HANDELING USERS PROPERLY YET
  users.users =
    lib.genAttrs host.users
    (username: user: {
      isNormalUser = true |> lib.mkDefault;
      initialPassword = username |> lib.mkDefault;
    })
    // {
      root.initialPassword = "root" |> lib.mkDefault;
    };

  nix.gc = {
    automatic = true |> lib.mkDefault;
    dates = "weekly" |> lib.mkDefault;
  };

  documentation.enable = false |> lib.mkDefault;

  nixpkgs.config.allowUnfree = true |> lib.mkDefault;
  environment.variables.NIXPKGS_ALLOW_UNFREE = 1 |> lib.mkDefault;

  services.dbus.implementation = "broker" |> lib.mkDefault;

  nix = {
    channel.enable = false |> lib.mkDefault;
    nixPath = ["nixpkgs=${inputs.nixpkgs}"] |> lib.mkDefault;

    settings = {
      experimental-features = ["flakes" "nix-command" "pipe-operators"] |> lib.mkDefault;
      auto-optimise-store = true |> lib.mkDefault;

      # TODO stable nixpkgs
      flake-registry = "" |> lib.mkDefault;
    };
  };

  networking.hostName = hostname |> lib.mkDefault;
  system.stateVersion = host.stateVersion |> lib.mkForce;
}
