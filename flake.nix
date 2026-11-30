{
  description = "Kwi terminal emulator";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    ghostty = {
      url = "github:ghostty-org/ghostty";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, ghostty }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];

      forAllSystems = nixpkgs.lib.genAttrs systems;

      makeKwi = system:
        let
          pkgs = import nixpkgs { inherit system; };
          ghosttyVt = ghostty.packages.${system}.libghostty-vt;
        in
        pkgs.stdenv.mkDerivation {
          pname = "kwi";
          version = "unstable";
          src = self;

          nativeBuildInputs = with pkgs; [
            cmake
            ninja
            pkg-config
            kdePackages.extra-cmake-modules
            qt6.wrapQtAppsHook
          ];

          buildInputs = with pkgs; [
            qt6.qtbase
            qt6.qtdeclarative
            qt6.qttools
            qt6.qtsvg

            kdePackages.kconfig
            kdePackages.kcoreaddons
            kdePackages.kdbusaddons
            kdePackages.kguiaddons
            kdePackages.ki18n
            kdePackages.kio
            kdePackages.kirigami
            kdePackages.kirigami-addons
            kdePackages.kirigami-app-components
            kdePackages.kparts
            kdePackages.kpty
            kdePackages.knotifications
            kdePackages.kwindowsystem
            kdePackages.kxmlgui
            kdePackages.kcolorscheme
            kdePackages.kwidgetsaddons
            kdePackages.kiconthemes

            ghosttyVt
          ];

          cmakeFlags = [
            "-DBUILD_TESTING=OFF"
          ];
        };
    in
    {
      packages = forAllSystems (system: {
        default = makeKwi system;
        kwi = makeKwi system;
      });

      devShells = forAllSystems (system:
        let
          pkg = makeKwi system;
        in {
          default = pkg;
        });
    };
}

