{ inputs, ... }:
{
  flake.nixosModules.llms =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        opencode
        inputs.claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    };
}
