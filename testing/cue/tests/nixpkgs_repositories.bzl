load("@rules_nixpkgs_core//:nixpkgs.bzl", "nixpkgs_local_repository")
load("@rules_nixpkgs_cue//:cue.bzl", "nixpkgs_cue_configure")

def nixpkgs_repositories():
    nixpkgs_local_repository(
        name = "nixpkgs",
        nix_file = "//:nixpkgs.nix",
        nix_file_deps = ["//:flake.lock"],
    )

    nixpkgs_cue_configure(
        name = "nixpkgs_cue",
        repository = "@nixpkgs",
        register = False,
    )
