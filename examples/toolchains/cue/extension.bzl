load("@rules_nixpkgs_cue//:cue.bzl", "nixpkgs_cue_configure")

def _cue_configure_impl(_module_ctx):
    nixpkgs_cue_configure(
        repository = "@nixpkgs",
        register = False,
    )

cue_configure = module_extension(
    implementation = _cue_configure_impl,
)
