{
  flake-parts,
  nixpkgs,
  ...
} @ inputs:
flake-parts.lib.mkFlake {inherit inputs;} {
  systems = ["x86_64-linux"];

  perSystem = {pkgs, ...}: {
    formatter = pkgs.alejandra;
  };

  flake.nixosConfigurations = let
    hosts = {
      "nyx" = {
        system = "x86_64-linux";
        stateVersion = "25.05";

        users = [
          "verz"
        ];
      };
    };

    inherit (nixpkgs) lib;
  in
    hosts
    |> lib.mapAttrs (hostname: host:
      lib.nixosSystem {
        inherit (host) system;

        specialArgs = {inherit hostname host inputs;};
        modules = [./hosts];
      });
}
