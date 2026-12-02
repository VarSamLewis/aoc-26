{
  description = "Advent of Code 2026 - Elixir scratchpad";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;

      perSystem =
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          beam = pkgs.beam.packages.erlang;
        in
        {
          inherit pkgs beam;

          # Run any Elixir script: `nix run .#exs -- hello-world.exs`
          exs = pkgs.writeShellApplication {
            name = "exs";
            runtimeInputs = [ beam.elixir ];
            text = ''
              if [ "$#" -eq 0 ]; then
                echo "usage: exs <script.exs> [args...]" >&2
                exit 1
              fi
              exec elixir "$@"
            '';
          };

          # Default app: run this repo's hello-world.exs.
          aoc = pkgs.writeShellApplication {
            name = "aoc";
            runtimeInputs = [ beam.elixir ];
            text = ''
              exec elixir ${self}/hello-world.exs "$@"
            '';
          };
        };
    in
    {
      devShells = forAllSystems (
        system:
        let
          p = perSystem system;
        in
        {
          default = p.pkgs.mkShell {
            packages = [
              p.beam.elixir
              p.beam.erlang
              p.beam.elixir-ls
              p.exs
              p.pkgs.git
            ]
            ++ p.pkgs.lib.optionals p.pkgs.stdenv.isLinux [ p.pkgs.perf ];

            shellHook = ''
              export ERL_AFLAGS="-kernel shell_history enabled"
              echo "== Elixir / AoC 2026 =="
              echo "Elixir: $(elixir --version | head -n 1)"
              echo ""
              echo "Run a script:  exs hello-world.exs"
              echo "REPL:          iex"
              echo "Perf stats:    perf stat -ddd -- <cmd>"
              echo ""
            '';
          };
        }
      );

      packages = forAllSystems (
        system:
        let
          p = perSystem system;
        in
        {
          default = p.exs;
          inherit (p) exs;
        }
      );

      apps = forAllSystems (
        system:
        let
          p = perSystem system;
        in
        {
          default = {
            type = "app";
            program = "${p.aoc}/bin/aoc";
          };
          exs = {
            type = "app";
            program = "${p.exs}/bin/exs";
          };
          elixir = {
            type = "app";
            program = "${p.beam.elixir}/bin/elixir";
          };
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
