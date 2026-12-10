{ pkgs ? import ./nixpkgs.nix { } }:
with pkgs;
mkShell {
  nativeBuildInputs = [ bazel_8 cacert git nix zlib libiconv ]
    ++ (lib.optional stdenv.hostPlatform.isDarwin [ darwin.apple_sdk.frameworks.Security ]);
}
