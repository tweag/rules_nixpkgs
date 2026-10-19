"""Module extension providing the Nix based Rust toolchain of this example."""

load("@rules_nixpkgs_rust//:rust.bzl", "nixpkgs_rust_configure")

def _rust_configure_impl(_module_ctx):
    nixpkgs_rust_configure(
        name = "nixpkgs_rust",
        default_edition = "2021",
        repository = "@nixpkgs",
        register = False,
    )

rust_configure = module_extension(
    implementation = _rust_configure_impl,
)
