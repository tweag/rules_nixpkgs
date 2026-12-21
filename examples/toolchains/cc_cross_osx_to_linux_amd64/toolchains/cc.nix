# We need to write a fancy nix file to handle the CC compiler due to OSX: https://github.com/tweag/rules_nixpkgs/issues/368
# What this file is basically saying is: if OSX, change the CXX compiler to use a bunch of Apple frameworks, LLVM libs,
# libc++ instead of libstdc++, and some additional compiler flags to ignore some warnings, otherwise, just use clang11
let
  pkgs = import <nixpkgs> {};
in let
  clang = pkgs.clang_16;
  darwinCC =
    # Work around https://github.com/NixOS/nixpkgs/issues/42059.
    # See also https://github.com/NixOS/nixpkgs/pull/41589.
    pkgs.wrapCCWith rec {
      cc = clang;
      extraBuildCommands = with pkgs.darwin.apple_sdk.frameworks; ''
        echo "-Wno-unused-command-line-argument" >> $out/nix-support/cc-cflags
        echo "-Wno-elaborated-enum-base" >> $out/nix-support/cc-cflags
        echo "-isystem ${pkgs.llvmPackages_16.libcxx.dev}/include/c++/v1" >> $out/nix-support/cc-cflags
        echo "-isystem ${pkgs.llvmPackages_16.clang-unwrapped.lib}/lib/clang/${cc.version}/include" >> $out/nix-support/cc-cflags
        echo "-L${pkgs.llvmPackages_16.libcxx}/lib" >> $out/nix-support/cc-cflags
        echo "-L${pkgs.llvmPackages_16.libcxxabi}/lib" >> $out/nix-support/cc-cflags
        echo "-resource-dir=${pkgs.stdenv.cc}/resource-root" >> $out/nix-support/cc-cflags
      '';
    };
  linuxCC = pkgs.wrapCCWith rec {
    cc = clang;
    bintools = pkgs.stdenv.cc.bintools;
    extraPackages = [pkgs.glibc.static];
    extraBuildCommands = ''
      echo "-isystem ${pkgs.llvmPackages_16.clang-unwrapped.lib}/lib/clang/${cc.version}/include" >> $out/nix-support/cc-cflags
      echo "-L ${pkgs.glibc.static}/lib" >> $out/nix-support/cc-ldflags
      echo "-resource-dir=${cc}/resource-root" >> $out/nix-support/cc-cflags
    '';
  };
in
  pkgs.buildEnv (
    let
      cc = 
        if pkgs.stdenv.hostPlatform.isDarwin 
        then darwinCC 
        else linuxCC;
      extraPaths = 
        if pkgs.stdenv.hostPlatform.isDarwin 
        then [ pkgs.darwin.cctools ] 
        else [ ];
    in {
      name = "bazel-nixpkgs-cc";
      # XXX: `gcov` is missing in `/bin`.
      #   It exists in `stdenv.cc.cc` but that collides with `stdenv.cc`.
      paths = [cc cc.bintools] ++ extraPaths;
      pathsToLink = ["/bin"];
      passthru = {
        inherit (cc) isClang targetPrefix;
        orignalName = cc.name;
      };
    }
  )
