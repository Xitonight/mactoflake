{
  flake.nixosModules.nix =
    { inputs, username, ... }:
    {
      nix.settings = {
        commit-lock-file-summary = "chore(deps): update flake.lock";
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        auto-optimise-store = true;
        trusted-users = [
          "root"
          "${username}"
        ];
      };

      programs.nix-index-database.comma.enable = true;

      # Pin `nixpkgs` used by ad-hoc `nix run nixpkgs#...` / `nix shell nixpkgs#...`
      # to the same revision as the flake.
      nix.registry.nixpkgs.flake = inputs.nixpkgs;

      nixpkgs.config = {
        allowUnfree = true;
        # obsidian bundles an EOL Electron runtime flagged insecure by nixpkgs.
        permittedInsecurePackages = [ "electron-39.8.10" ];
      };
    };

  flake.homeModules.nix =
    { inputs, ... }:
    {
      imports = [ inputs.nix-index-database.homeModules.default ];
      programs.nix-index-database.comma.enable = true;
    };
}
