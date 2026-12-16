{
  description = "OpenMausBot desktop app (latest release from GitHub)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      pname = "openmausbot";
      # Release metadata is read from release.json (not hardcoded here).
      # To fetch/install the latest desktop release, run: ./update.sh
      # That script resolves the latest GitHub release (.AppImage) and
      # records its version+hash.
      release = builtins.fromJSON (builtins.readFile ./release.json);
    in
    {
      packages.${system}.default =
        pkgs.appimageTools.wrapType2
          (finalAttrs: {
            inherit pname;
            version = release.version;

            src = pkgs.fetchurl {
              url = release.url;
              hash = release.hash;
            };

            extraPkgs = pkgs: [ pkgs.libsecret ];

            nativeBuildInputs = [ pkgs.makeWrapper ];

            extraInstallCommands = ''
              wrapProgram $out/bin/openmausbot \
                --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"

              install -m 444 -D ${finalAttrs.contents}/com.openmausbot.app.desktop \
                $out/share/applications/com.openmausbot.app.desktop
              substituteInPlace $out/share/applications/com.openmausbot.app.desktop \
                --replace-fail 'Exec=AppRun' 'Exec=openmausbot'

              install -m 444 -D ${finalAttrs.contents}/usr/share/icons/hicolor/scalable/apps/openmausbot.svg \
                $out/share/icons/hicolor/scalable/apps/openmausbot.svg
            '';

            meta = {
              description = "A local-first chat app for running a team of AI agents";
              homepage = "https://github.com/milind-soni/OpenMausBot";
              license = pkgs.lib.licenses.asl20;
              platforms = [ "x86_64-linux" ];
              mainProgram = "openmausbot";
            };
          });
    };
}
