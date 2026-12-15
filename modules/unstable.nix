{ inputs, ... }:

{
  # Bump: nix flake update nixpkgs-unstable. This also moves ollama-cuda — run
  # the dry-run in modules/ollama.nix first to confirm it still comes from cache.
  nixpkgs.overlays = [
    (final: prev: {
      unstable = import inputs.nixpkgs-unstable {
        inherit (prev.stdenv.hostPlatform) system;
        config.allowUnfree = true;
      };

      # Stable trails upstream by weeks.
      claude-code = final.unstable.claude-code;
      atuin = final.unstable.atuin;

      # NIXPKGS-PIN: Joplin sync rejects clients older than 3.7.0, and 26.05
      # ships 3.5.x. Drop once this prints 3.7 or later:
      #   nix eval --raw --inputs-from . nixpkgs#joplin-desktop.version
      joplin-desktop = final.unstable.joplin-desktop;
    })
  ];
}
