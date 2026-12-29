{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    stm32cubec0-source = {
      url = "git+https://github.com/STMicroelectronics/STM32CubeC0?submodules=1";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, stm32cubec0-source, ... }:
    let
      forAllSystems = nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed;
    in
    {
      devShell = forAllSystems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
        in
        pkgs.mkShell rec {
          buildInputs = with pkgs; [
            # pkgs.pkgsCross.avr.buildPackages.gcc
            # pkgs.pkgsCross.avr.avrlibc
            gcc-arm-embedded
            cmake
            ninja
            gnumake

            # dev
            openocd
            clang-tools
            unixtools.xxd
            just
            pkg-config
          ];

          LD_LIBRARY_PATH = "${pkgs.lib.makeLibraryPath buildInputs}";
          CMAKE_EXPORT_COMPILE_COMMANDS = "1";
          STM32_CUBE_LIB_PATH = "${stm32cubec0-source}";
        }
      );
    };
}
