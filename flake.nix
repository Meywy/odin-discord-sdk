{
  description = "odin-discord-sdk: Odin bindings for Discord Rich Presence via the Social SDK";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };

        # Libraries that Discord's libdiscord_partner_sdk.so links against.
        discordDeps = with pkgs; [
          alsa-lib        # libasound.so.2
          libpulseaudio   # libpulse.so.0
          xorg.libX11     # libX11.so.6
          stdenv.cc.cc.lib
        ];
      in
      {
        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            odin
            ols
            git
          ] ++ discordDeps;

          shellHook = ''
            # Where your own Discord .so lives
            export DISCORD_LIB_DIR="$PWD/lib/linux"

            # Make both the LINKER (link time) and the LOADER (run time)
            # find ALSA / PulseAudio / X11 plus your Discord .so.
            export LIBRARY_PATH="${pkgs.lib.makeLibraryPath discordDeps}:$DISCORD_LIB_DIR:${"$"}{LIBRARY_PATH:-}"
            export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath discordDeps}:$DISCORD_LIB_DIR:${"$"}{LD_LIBRARY_PATH:-}"

            echo "odin-discord-sdk dev shell"
            echo "  odin version: $(odin version 2>/dev/null || echo 'not found')"
            echo "  Discord .so : $DISCORD_LIB_DIR/libdiscord_partner_sdk.so"
          '';
        };

        formatter = pkgs.nixpkgs-fmt;
      });
}
