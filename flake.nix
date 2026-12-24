{
  # Libre-TrainSim-JMR — reproducible Godot 4.7 runtime (R6).
  #
  # Pins nixpkgs to a fixed revision (see flake.lock) so every contributor
  # gets the exact validated toolchain:
  #   - godot_4 = Godot 4.7.2-stable
  #   - mesa    = Mesa 26.3.2 (Vulkan driver used on non-NixOS machines)
  #
  # Usage:
  #   nix build .#mesa --no-link --print-out-paths   # resolve the Mesa store path
  #   nix shell .#godot -c godot --path src          # run Godot
  #   nix develop                                    # dev shell (godot on PATH)
  #
  # See testing/run_game.sh for the resolution cascade (flake -> channel ->
  # already-present store path).

  description = "Libre-TrainSim-JMR reproducible build/run environment";

  inputs = {
    # Track nixpkgs-unstable; the revision is frozen by flake.lock.
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in
    {
      packages.${system} = {
        godot = pkgs.godot_4;
        mesa = pkgs.mesa;
        default = self.packages.${system}.godot;
      };

      devShells.${system}.default = pkgs.mkShell {
        packages = [
          pkgs.godot_4
          pkgs.mesa
        ];
      };
    };
}
