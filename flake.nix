{
  # CONTAINS INPUTS ONLY
  inputs = {
    # superior window manager
    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # user environment management
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # allows ephemeral root setup
    # TODO switch to preservation later
    impermanence.url = "github:nix-community/impermanence";

    # declarative disk management
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # modular framework for nix flakes
    flake-parts.url = "github:hercules-ci/flake-parts";

    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  # MINIMAL IMPORT OF OUTPUTS
  outputs = inputs: inputs |> import ./outputs.nix;
}
