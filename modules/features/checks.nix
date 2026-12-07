{ inputs, ... }:
{
  perSystem =
    { pkgs, ... }:
    let
      src = inputs.self;
    in
    {
      # Run with `nix flake check` or build one with `nix build .#checks.<system>.<name>`.
      checks = {
        statix = pkgs.runCommand "statix-check" { nativeBuildInputs = [ pkgs.statix ]; } ''
          cd ${src}
          statix check .
          touch $out
        '';

        deadnix = pkgs.runCommand "deadnix-check" { nativeBuildInputs = [ pkgs.deadnix ]; } ''
          cd ${src}
          deadnix --fail .
          touch $out
        '';
      };
    };
}
