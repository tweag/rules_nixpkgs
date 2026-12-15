{ pkgs ? import ./nixpkgs.nix { } }:

pkgs.mkShellNoCC {
  nativeBuildInputs = [ pkgs.nix pkgs.bazel_8 pkgs.jdk25 ]
    # rules_python's hermetic Python repository rule calls install_name_tool on macOS.
    ++ pkgs.lib.optional pkgs.stdenv.hostPlatform.isDarwin pkgs.cctools;
  env.BAZEL_DO_NOT_DETECT_CPP_TOOLCHAIN = "1";
}
