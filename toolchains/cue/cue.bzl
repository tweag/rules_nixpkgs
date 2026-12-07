"""<!-- Edit the docstring in `toolchains/cue/cue.bzl` and run `bazel run //docs:update-README.md` to change this repository's `README.md`. -->

Rules for importing a [CUE](https://cuelang.org) toolchain from Nixpkgs.

## Rules

* [nixpkgs_cue_configure](#nixpkgs_cue_configure)
"""

load("@rules_nixpkgs_core//:nixpkgs.bzl", "nixpkgs_package")
load("@rules_nixpkgs_core//:util.bzl", "default_constraints")

cue_build = """
package(default_visibility = ["//visibility:public"])

exports_files(["bin/cue"])
"""

cue_toolchain_build = """
load("@{rules_cue}//tools/cue:toolchain.bzl", "cue_toolchains")

cue_toolchains(
    name = "cue_nix",
    binary = "@{package_repo}//:bin/cue",
    constraint_values = {constraint_values},
    visibility = ["//visibility:public"],
)
"""

def _nixpkgs_cue_toolchain_impl(repository_ctx):
    constraint_values = list(repository_ctx.attr.constraint_values) or [
        str(Label(constraint))
        for constraint in default_constraints(repository_ctx)
    ]
    constraint_values.append(str(Label("@rules_nixpkgs_core//constraints:support_nix")))
    build_content = cue_toolchain_build.format(
        rules_cue = repository_ctx.attr.rules_cue_repo_name,
        package_repo = repository_ctx.attr.package_repo,
        constraint_values = repr(constraint_values),
    )
    repository_ctx.file("BUILD.bazel", executable = False, content = build_content)

nixpkgs_cue_toolchain = repository_rule(
    implementation = _nixpkgs_cue_toolchain_impl,
    attrs = {
        "constraint_values": attr.string_list(),
        "package_repo": attr.string(
            doc = "name of the nixpkgs_package repository providing the cue tool",
        ),
        "rules_cue_repo_name": attr.string(
            default = "rules_cue",
            doc = "name of the rules_cue repository, defaults to rules_cue"
        ),
    },
    doc = """
    Set up the CUE toolchain
    """,
)

def nixpkgs_cue_configure(
        name = "nixpkgs_cue",
        attribute_path = "cue",
        repository = None,
        repositories = {},
        nix_file = None,
        nix_file_deps = [],
        nix_file_content = None,
        nixopts = [],
        fail_not_supported = True,
        quiet = False,
        constraint_values = None,
        register = True,
        rules_cue_repo_name = "rules_cue"):
    """Use CUE toolchain from Nixpkgs.

    By default, [rules_cue](https://github.com/seh/rules_cue) downloads prebuilt
    `cue` binaries for a fixed set of CUE versions. This rule provides the `cue`
    tool from Nixpkgs instead.

    If the Nix derivation to use is customized with `nix_file` or
    `nix_file_content`, it must contain an executable `bin/cue`.

    #### Example

    rules_cue only supports bzlmod, and requires Bazel version 8.3.0 or above.

    ```bzl
    # extensions.bzl
    load("@rules_nixpkgs_cue//:cue.bzl", "nixpkgs_cue_configure")

    def _nix_cue_impl(module_ctx):
        nixpkgs_cue_configure(
            repository = "@nixpkgs",
            register = False,
        )

    nix_cue = module_extension(implementation = _nix_cue_impl)
    ```

    Then, register the toolchain in your `MODULE.bazel` file:

    ```bzl
    # MODULE.bazel
    bazel_dep(name = "rules_nixpkgs_core", version = "0.14.1")
    bazel_dep(name = "rules_nixpkgs_cue", version = "0.14.1")
    bazel_dep(name = "rules_cue", version = "0.20.0")

    nix_repo = use_extension("@rules_nixpkgs_core//extensions:repository.bzl", "nix_repo")
    nix_repo.default(name = "nixpkgs")
    use_repo(nix_repo, "nixpkgs")

    nix_cue = use_extension("//:extensions.bzl", "nix_cue")
    use_repo(nix_cue, "nixpkgs_cue_toolchain")

    register_toolchains("@nixpkgs_cue_toolchain//:all")
    ```

    Args:
      name: Unique name for the repository containing the `cue` tool. The toolchains are defined in the repository `<name>_toolchain`.
      attribute_path: The nixpkgs attribute path for the `cue` derivation to use.
      repository: A repository label identifying which Nixpkgs to use. Equivalent to `repositories = { "nixpkgs": ...}`.
      repositories: A dictionary mapping `NIX_PATH` entries to repository labels.

        Setting it to
        ```
        repositories = { "myrepo" : "//:myrepo" }
        ```
        for example would replace all instances of `<myrepo>` in the called nix code by the path to the target `"//:myrepo"`. See the [relevant section in the nix manual](https://nixos.org/nix/manual/#env-NIX_PATH) for more information.

        Specify one of `repository` or `repositories`.
      nix_file: A file containing an expression for a Nix derivation that provides `bin/cue`. Takes precedence over `attribute_path`.
      nix_file_deps: Dependencies of `nix_file` if any.
      nix_file_content: An expression for a Nix derivation that provides `bin/cue`. Takes precedence over `attribute_path`.
      fail_not_supported: See [`nixpkgs_package`](../../core/README.md#nixpkgs_package-fail_not_supported).
      quiet: Whether to hide the output of the Nix command.
      constraint_values: Constraints that the execution platform and the target platform must satisfy for Bazel to select the toolchains. Defaults to the CPU and OS of the host. The `@rules_nixpkgs_core//constraints:support_nix` constraint is always added.
      register: Automatically register the generated toolchain if set to True.
      rules_cue_repo_name: The name of the rules_cue repository.
    """

    nixopts = list(nixopts)
    nix_file_deps = list(nix_file_deps)

    custom_nix_expr = None
    if nix_file and nix_file_content:
        fail("Cannot specify both 'nix_file' and 'nix_file_content'.")
    elif nix_file:
        custom_nix_expr = "import $(location {})".format(nix_file)
        nix_file_deps.append(nix_file)
    elif nix_file_content:
        custom_nix_expr = nix_file_content

    if custom_nix_expr:
        nixopts.extend([
            "--arg",
            "cueExpr",
            custom_nix_expr,
        ])
    else:
        nixopts.extend([
            "--argstr",
            "cueAttrPath",
            attribute_path,
        ])

    nixpkgs_package(
        name = name,
        repository = repository,
        repositories = repositories,
        nix_file = Label("//:cue.nix"),
        nix_file_deps = nix_file_deps,
        build_file_content = cue_build,
        nixopts = nixopts,
        fail_not_supported = fail_not_supported,
        quiet = quiet,
    )
    toolchain_repo = name + "_toolchain"
    nixpkgs_cue_toolchain(
        name = toolchain_repo,
        package_repo = name,
        constraint_values = constraint_values,
        rules_cue_repo_name = rules_cue_repo_name,
    )
    if register:
        native.register_toolchains("@{}//:all".format(toolchain_repo))
