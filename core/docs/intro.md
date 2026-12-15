<!-- The introduction of the generated README.md. Edit this file and run
     `bazel run --config=bzlmod //docs:update-README.md` in this directory. -->

# rules_nixpkgs_core

Core module of [rules_nixpkgs][rules_nixpkgs]: use [Nix][nix] and the
[Nixpkgs][nixpkgs] package set to import external dependencies (like system
packages) into [Bazel][bazel] hermetically. If a dependency changes, Bazel
correctly rebuilds targets, and only those targets that use the changed
dependency. See the [guide][guide] for a step-by-step introduction.

This module provides the module extensions to declare a Nixpkgs revision
(`nix_repo`), to import Nixpkgs packages (`nix_pkg`) and to import packages
from a Flake (`rules_nixpkgs`). Toolchains for specific languages are provided
by sibling modules, see [Toolchains](#toolchains).

## Setup

Requires Bazel 6 or later (on Bazel 6, enable bzlmod with `common --enable_bzlmod`
in `.bazelrc`) and [Nix][nix] installed on the machine that fetches
dependencies.

Add the module to your `MODULE.bazel` and declare which revision of Nixpkgs
to use:

```starlark
bazel_dep(name = "rules_nixpkgs_core", version = "0.14.2")

nix_repo = use_extension("@rules_nixpkgs_core//extensions:repository.bzl", "nix_repo")
nix_repo.github(
    name = "nixpkgs",
    tag = "25.05",  # or commit = "..."
    sha256 = "130b4257b3d53bfbfea6d61fb76d4751a3989a4a09a28615ff77516a82b3924d",
)
use_repo(nix_repo, "nixpkgs")
```

The repository is then available as `@nixpkgs` to all your modules.

## Importing packages

Declare packages by their attribute path in Nixpkgs. Each package becomes an
external repository that is named after the attribute path (or after `name`,
if given):

```starlark
nix_pkg = use_extension("@rules_nixpkgs_core//extensions:package.bzl", "nix_pkg")
nix_pkg.attr(
    attr = "hello",
)
use_repo(nix_pkg, "hello")
```

```starlark
# BUILD file
genrule(
    name = "greeting",
    srcs = ["@hello//:bin"],
    outs = ["greeting.txt"],
    cmd = "$(locations @hello//:bin) > $@",
)
```

Every imported package provides the filegroups `:bin` (everything in `bin/`),
`:lib` (`.so`, `.dylib` and `.a` files under `lib/`) and `:include` (headers
under `include/`). Use `build_file` or `build_file_content` to export other
files.

Further tags of the `nix_pkg` extension:

* `nix_pkg.file(...)` / `nix_pkg.expr(...)`: import a package from a Nix
  expression in a file or given inline, instead of an attribute path.
* `nix_pkg.default(attr = "hello")`: in a module other than the root module,
  refer to a package that the root module declares.

The `repo` and `repos` attributes select the Nix repository to import from.
All tags and attributes are documented in the [API reference](#api-reference)
below.

## Other Nixpkgs sources

Besides `nix_repo.github(...)`, the `nix_repo` extension offers the tags `http`
(download a tarball), `file` and `expr` (Nixpkgs defined by a local Nix
expression), and `flake` (Nixpkgs pinned by a `flake.lock`). A module other than
the root module refers to the root's Nixpkgs with `nix_repo.default(name = "nixpkgs")`.

## Flake packages

Import a package from a local Flake:

```starlark
rules_nixpkgs = use_extension("@rules_nixpkgs_core//extensions:rules_nixpkgs.bzl", "rules_nixpkgs")
rules_nixpkgs.flake_package(
    name = "flake-hello",
    nix_flake_file = "//:flake.nix",
    nix_flake_lock_file = "//:flake.lock",
    package = "hello",
)
use_repo(rules_nixpkgs, "flake-hello")
```

## Toolchains

Toolchains are provided by sibling modules, which are part of each
[rules_nixpkgs release][releases] but not currently published to the Bazel Central
Registry. Add them with an `archive_override`, for example for C++:

```starlark
bazel_dep(name = "rules_nixpkgs_cc")
archive_override(
    module_name = "rules_nixpkgs_cc",
    integrity = "sha256-OAhBPNjR4yzxPwq99vvb8MCxO8gMusO3qiwkS1lbsN0=",
    strip_prefix = "rules_nixpkgs-0.14.2/toolchains/cc",
    urls = "https://github.com/tweag/rules_nixpkgs/releases/download/v0.14.2/rules_nixpkgs-0.14.2.tar.gz",
)
```

The available modules are `rules_nixpkgs_cc`, `rules_nixpkgs_go`,
`rules_nixpkgs_java`, `rules_nixpkgs_nodejs`, `rules_nixpkgs_posix`,
`rules_nixpkgs_python` and `rules_nixpkgs_rust`. See the
[examples][examples] for the complete setup of each toolchain; when using a
toolchain, also declare Nix support for the host platform in `.bazelrc`:

```
build --host_platform=@rules_nixpkgs_core//platforms:host
```

## Legacy `WORKSPACE` setups

`WORKSPACE` setups use the repository rules documented in the
[top-level README][readme] instead of the module extensions above.

# API reference

[bazel]: https://bazel.build
[examples]: https://github.com/tweag/rules_nixpkgs/tree/master/examples/toolchains
[guide]: https://github.com/tweag/rules_nixpkgs/blob/master/guide.md
[nix]: https://nixos.org/nix
[nixpkgs]: https://github.com/NixOS/nixpkgs
[readme]: https://github.com/tweag/rules_nixpkgs/blob/master/README.md
[releases]: https://github.com/tweag/rules_nixpkgs/releases
[rules_nixpkgs]: https://github.com/tweag/rules_nixpkgs
