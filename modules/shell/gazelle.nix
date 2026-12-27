{
  inputs,
  ...
}:
{
  flake.homeModules.gazelle =
    { pkgs, ... }:
    let
      gazelle =
        inputs.gazelle-tui.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs
          (old: {
            # gazelle-tui installs files directly into $out/share/gazelle-tui/
            # without .dist-info metadata, which fails nixpkgs' pythonMetadataCheckPhase.
            dontCheckPythonMetadata = true;

            # Disable Textual ANSI color mode so DataTable headers use the
            # user-theme palette ($panel / $foreground) instead of the
            # terminal's ansi_bright_blue behind ansi_default foreground.
            postInstall = (old.postInstall or "") + ''
              substituteInPlace "$out/share/gazelle-tui/app.py" \
                --replace-fail "ansi_color = True" "ansi_color = False"
            '';
          });
    in
    {
      imports = [ inputs.gazelle-tui.homeModules.gazelle ];

      programs.gazelle = {
        enable = true;
        settings.theme = "user-theme";
      };

      home.packages = [
        gazelle
      ];
    };
}
