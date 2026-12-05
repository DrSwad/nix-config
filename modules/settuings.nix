{ inputs, pkgs, ... }:

{
  environment.systemPackages = [
    inputs.nur-anotherhadi.packages.${pkgs.stdenv.hostPlatform.system}.settuings
  ];
}
