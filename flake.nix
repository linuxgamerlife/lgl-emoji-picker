{
  description = "LGL Emoji Picker - keyboard-driven emoji picker for Linux";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;

      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      forAllSystems = f: lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      # Keep the version in sync with gtk/CMakeLists.txt and packaging/lgl-emoji-picker.spec.
      mkEmojiPicker =
        pkgs:
        pkgs.stdenv.mkDerivation {
          pname = "lgl-emoji-picker";
          version = "1.5.2";

          src = self;

          nativeBuildInputs = with pkgs; [
            cmake
            ninja
            pkg-config
            glib
            wrapGAppsHook4
          ];

          buildInputs = with pkgs; [
            gtkmm4
            libadwaita
            gsettings-desktop-schemas
          ];

          # Clipboard helper fallbacks use fixed /usr/bin paths and normal copying
          # goes through GTK, so there are no PATH-based runtime tools to wrap.

          cmakeFlags = [ "-DBUILD_TESTING=ON" ];
          doCheck = true;

          meta = {
            description = "Keyboard-driven emoji picker with search and recent history";
            homepage = "https://github.com/linuxgamerlife/lgl-emoji-picker";
            license = lib.licenses.mit;
            mainProgram = "lgl-emoji-picker";
            platforms = systems;
          };
        };
    in
    {
      packages = forAllSystems (pkgs: {
        default = mkEmojiPicker pkgs;
        lgl-emoji-picker = mkEmojiPicker pkgs;
      });

      overlays.default = final: _prev: {
        lgl-emoji-picker = mkEmojiPicker final;
      };

      apps = forAllSystems (pkgs: {
        default = {
          type = "app";
          program = "${mkEmojiPicker pkgs}/bin/lgl-emoji-picker";
        };
      });
    };
}
