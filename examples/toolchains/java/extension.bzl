load("@rules_nixpkgs_java//:java.bzl", "nixpkgs_java_configure")
load("@rules_nixpkgs_cc//:cc.bzl", "nixpkgs_cc_configure")

_JDK_VERSION = "25"

def _toolchain_configure_impl(module_ctx):
    nixpkgs_java_configure(
        name = "nixpkgs_java_runtime",
        attribute_path = "jdk{}.home".format(_JDK_VERSION),
        repository = "@nixpkgs",
        toolchain = True,
        toolchain_name = "nixpkgs_java",
        toolchain_version = _JDK_VERSION,
        register = False,
    )

    nixpkgs_cc_configure(
        name = "nixpkgs_config_cc",
        repository = "@nixpkgs",
        register = False,
    )

toolchain_configure = module_extension(
    implementation = _toolchain_configure_impl,
)
