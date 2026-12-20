# Exactly one of cueAttrPath or cueExpr must be set.

let
  pkgs = import <nixpkgs> {
    config = { };
    overlays = [ ];
  };
in { cueAttrPath ? null, cueExpr ? null }:
let
  inherit (pkgs) lib;

  cue =
    if cueExpr != null then
      cueExpr
    else
      lib.attrByPath (lib.splitString "." cueAttrPath)
        (throw "nixpkgs_cue_configure: attribute `${cueAttrPath}` not found in nixpkgs.")
        pkgs;
in
pkgs.symlinkJoin {
  name = "bazel-cue-toolchain";
  paths = [ (lib.getBin cue) ];
  postBuild = ''
    if [ ! -x "$out/bin/cue" ]; then
      echo "nixpkgs_cue_configure: the provided cue derivation should contain an executable \`bin/cue\`." >&2
      exit 1
    fi
  '';
}
