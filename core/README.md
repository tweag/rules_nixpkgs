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
<!-- Generated with Stardoc: http://skydoc.bazel.build -->

Declare the Nix repositories that packages and toolchains are imported from.

<a id="nix_repo"></a>

## nix_repo

<pre>
nix_repo = use_extension("@rules_nixpkgs_core//extensions:repository.bzl", "nix_repo")
nix_repo.default(<a href="#nix_repo.default-name">name</a>)
nix_repo.github(<a href="#nix_repo.github-name">name</a>, <a href="#nix_repo.github-commit">commit</a>, <a href="#nix_repo.github-integrity">integrity</a>, <a href="#nix_repo.github-org">org</a>, <a href="#nix_repo.github-repo">repo</a>, <a href="#nix_repo.github-sha256">sha256</a>, <a href="#nix_repo.github-tag">tag</a>)
nix_repo.http(<a href="#nix_repo.http-name">name</a>, <a href="#nix_repo.http-integrity">integrity</a>, <a href="#nix_repo.http-sha256">sha256</a>, <a href="#nix_repo.http-strip_prefix">strip_prefix</a>, <a href="#nix_repo.http-url">url</a>, <a href="#nix_repo.http-urls">urls</a>)
nix_repo.file(<a href="#nix_repo.file-name">name</a>, <a href="#nix_repo.file-file">file</a>, <a href="#nix_repo.file-file_deps">file_deps</a>)
nix_repo.expr(<a href="#nix_repo.expr-name">name</a>, <a href="#nix_repo.expr-expr">expr</a>, <a href="#nix_repo.expr-file_deps">file_deps</a>)
nix_repo.flake(<a href="#nix_repo.flake-name">name</a>, <a href="#nix_repo.flake-file_deps">file_deps</a>, <a href="#nix_repo.flake-lock_file">lock_file</a>)
</pre>

Declare a Nixpkgs (or other Nix) repository to import packages from. The root module defines a repository with the `github`, `http`, `file`, `expr` or `flake` tag, other modules refer to it with the `default` tag.


**TAG CLASSES**

<a id="nix_repo.default"></a>

### default

Depend on this global default repository. May not be used on an isolated module extension.

**Attributes**

| Name  | Description | Type | Mandatory | Default |
| :------------- | :------------- | :------------- | :------------- | :------------- |
| <a id="nix_repo.default-name"></a>name |  Use this global default repository.   | <a href="https://bazel.build/concepts/labels#target-names">Name</a> | required |  |

<a id="nix_repo.github"></a>

### github

Import a Nix repository from Github. May only be used on an isolated module extension or in the root module or rules_nixpkgs_core.

**Attributes**

| Name  | Description | Type | Mandatory | Default |
| :------------- | :------------- | :------------- | :------------- | :------------- |
| <a id="nix_repo.github-name"></a>name |  A unique name for this repository. The name must be unique within the requesting module.   | <a href="https://bazel.build/concepts/labels#target-names">Name</a> | required |  |
| <a id="nix_repo.github-commit"></a>commit |  The Git commit to download. Specify one of `tag` or `commit`.   | String | optional |  `""`  |
| <a id="nix_repo.github-integrity"></a>integrity |  Expected checksum in Subresource Integrity format of the file downloaded. This must match the checksum of the file downloaded. _It is a security risk to omit the checksum as remote files can change._ At best omitting this field will make your build non-hermetic. It is optional to make development easier but either this attribute or `sha256` should be set before shipping.   | String | optional |  `""`  |
| <a id="nix_repo.github-org"></a>org |  The GitHub organization hosting the repository.   | String | optional |  `"NixOS"`  |
| <a id="nix_repo.github-repo"></a>repo |  The name of the GitHub repository.   | String | optional |  `"nixpkgs"`  |
| <a id="nix_repo.github-sha256"></a>sha256 |  The expected SHA-256 of the file downloaded. This must match the SHA-256 of the file downloaded. _It is a security risk to omit the SHA-256 as remote files can change._ At best omitting this field will make your build non-hermetic. It is optional to make development easier but either this attribute or `integrity` should be set before shipping.   | String | optional |  `""`  |
| <a id="nix_repo.github-tag"></a>tag |  The Git tag to download. Specify one of `tag` or `commit`.   | String | optional |  `""`  |

<a id="nix_repo.http"></a>

### http

Import a Nix repository from an HTTP URL. May only be used on an isolated module extension or in the root module or rules_nixpkgs_core.

**Attributes**

| Name  | Description | Type | Mandatory | Default |
| :------------- | :------------- | :------------- | :------------- | :------------- |
| <a id="nix_repo.http-name"></a>name |  A unique name for this repository. The name must be unique within the requesting module.   | <a href="https://bazel.build/concepts/labels#target-names">Name</a> | required |  |
| <a id="nix_repo.http-integrity"></a>integrity |  Expected checksum in Subresource Integrity format of the file downloaded. This must match the checksum of the file downloaded. _It is a security risk to omit the checksum as remote files can change._ At best omitting this field will make your build non-hermetic. It is optional to make development easier but either this attribute or `sha256` should be set before shipping.   | String | optional |  `""`  |
| <a id="nix_repo.http-sha256"></a>sha256 |  The expected SHA-256 of the file downloaded. This must match the SHA-256 of the file downloaded. _It is a security risk to omit the SHA-256 as remote files can change._ At best omitting this field will make your build non-hermetic. It is optional to make development easier but either this attribute or `integrity` should be set before shipping.   | String | optional |  `""`  |
| <a id="nix_repo.http-strip_prefix"></a>strip_prefix |  A directory prefix to strip from the extracted files.   | String | optional |  `""`  |
| <a id="nix_repo.http-url"></a>url |  URL to download from. Specify one of `url` or `urls`.   | String | optional |  `""`  |
| <a id="nix_repo.http-urls"></a>urls |  List of URLs to download from. Specify one of `url` or `urls`.   | List of strings | optional |  `[]`  |

<a id="nix_repo.file"></a>

### file

Import a Nix repository from a local file. May only be used on an isolated module extension or in the root module or rules_nixpkgs_core.

**Attributes**

| Name  | Description | Type | Mandatory | Default |
| :------------- | :------------- | :------------- | :------------- | :------------- |
| <a id="nix_repo.file-name"></a>name |  A unique name for this repository. The name must be unique within the requesting module.   | <a href="https://bazel.build/concepts/labels#target-names">Name</a> | required |  |
| <a id="nix_repo.file-file"></a>file |  The file containing the Nix expression.   | <a href="https://bazel.build/concepts/labels">Label</a> | required |  |
| <a id="nix_repo.file-file_deps"></a>file_deps |  List of files required by the Nix expression.   | <a href="https://bazel.build/concepts/labels">List of labels</a> | optional |  `[]`  |

<a id="nix_repo.expr"></a>

### expr

Import a Nix repository from a Nix expression. May only be used on an isolated module extension or in the root module or rules_nixpkgs_core.

**Attributes**

| Name  | Description | Type | Mandatory | Default |
| :------------- | :------------- | :------------- | :------------- | :------------- |
| <a id="nix_repo.expr-name"></a>name |  A unique name for this repository. The name must be unique within the requesting module.   | <a href="https://bazel.build/concepts/labels#target-names">Name</a> | required |  |
| <a id="nix_repo.expr-expr"></a>expr |  The Nix expression.   | String | required |  |
| <a id="nix_repo.expr-file_deps"></a>file_deps |  List of files required by the Nix expression.   | <a href="https://bazel.build/concepts/labels">List of labels</a> | optional |  `[]`  |

<a id="nix_repo.flake"></a>

### flake

Import a Nix repository from a flake.lock file. May only be used on an isolated module extension or in the root module or rules_nixpkgs_core.

**Attributes**

| Name  | Description | Type | Mandatory | Default |
| :------------- | :------------- | :------------- | :------------- | :------------- |
| <a id="nix_repo.flake-name"></a>name |  A unique name for this repository. The name must be unique within the requesting module.   | <a href="https://bazel.build/concepts/labels#target-names">Name</a> | required |  |
| <a id="nix_repo.flake-file_deps"></a>file_deps |  List of files required by the Nix expression.   | <a href="https://bazel.build/concepts/labels">List of labels</a> | optional |  `[]`  |
| <a id="nix_repo.flake-lock_file"></a>lock_file |  The flake.lock file.   | <a href="https://bazel.build/concepts/labels">Label</a> | required |  |


<!-- Generated with Stardoc: http://skydoc.bazel.build -->

Import Nixpkgs packages as external repositories.

<a id="nix_pkg"></a>

## nix_pkg

<pre>
nix_pkg = use_extension("@rules_nixpkgs_core//extensions:package.bzl", "nix_pkg")
nix_pkg.default(<a href="#nix_pkg.default-attr">attr</a>)
nix_pkg.attr(<a href="#nix_pkg.attr-name">name</a>, <a href="#nix_pkg.attr-attr">attr</a>, <a href="#nix_pkg.attr-build_file">build_file</a>, <a href="#nix_pkg.attr-build_file_content">build_file_content</a>, <a href="#nix_pkg.attr-nixopts">nixopts</a>, <a href="#nix_pkg.attr-repo">repo</a>, <a href="#nix_pkg.attr-repos">repos</a>)
nix_pkg.file(<a href="#nix_pkg.file-name">name</a>, <a href="#nix_pkg.file-attr">attr</a>, <a href="#nix_pkg.file-build_file">build_file</a>, <a href="#nix_pkg.file-build_file_content">build_file_content</a>, <a href="#nix_pkg.file-file">file</a>, <a href="#nix_pkg.file-file_deps">file_deps</a>, <a href="#nix_pkg.file-nixopts">nixopts</a>, <a href="#nix_pkg.file-repo">repo</a>, <a href="#nix_pkg.file-repos">repos</a>)
nix_pkg.expr(<a href="#nix_pkg.expr-name">name</a>, <a href="#nix_pkg.expr-attr">attr</a>, <a href="#nix_pkg.expr-build_file">build_file</a>, <a href="#nix_pkg.expr-build_file_content">build_file_content</a>, <a href="#nix_pkg.expr-expr">expr</a>, <a href="#nix_pkg.expr-file_deps">file_deps</a>, <a href="#nix_pkg.expr-nixopts">nixopts</a>, <a href="#nix_pkg.expr-repo">repo</a>, <a href="#nix_pkg.expr-repos">repos</a>)
</pre>

Import Nixpkgs packages as external repositories, named after their attribute path unless `name` is given.


**TAG CLASSES**

<a id="nix_pkg.default"></a>

### default

Import a globally unified Nix package from the default nixpkgs repository. May not be used on an isolated module extension.

**Attributes**

| Name  | Description | Type | Mandatory | Default |
| :------------- | :------------- | :------------- | :------------- | :------------- |
| <a id="nix_pkg.default-attr"></a>attr |  The attribute path of the package to import. The attribute path is a sequence of attribute names separated by dots.   | String | required |  |

<a id="nix_pkg.attr"></a>

### attr

Configure and import a Nix package by attribute path. Overrides default imports of this package. May only be used on an isolated module extension or in the root module or rules_nixpkgs_core.

**Attributes**

| Name  | Description | Type | Mandatory | Default |
| :------------- | :------------- | :------------- | :------------- | :------------- |
| <a id="nix_pkg.attr-name"></a>name |  Configure and import the package under this name instead of the attribute path. Other modules must pass this name to the `default` tag to refer to this package.   | <a href="https://bazel.build/concepts/labels#target-names">Name</a> | optional |  `""`  |
| <a id="nix_pkg.attr-attr"></a>attr |  The attribute path of the package to configure and import. The attribute path is a sequence of attribute names separated by dots.   | String | required |  |
| <a id="nix_pkg.attr-build_file"></a>build_file |  The file to use as the `BUILD` file for the external workspace generated for this package.<br><br>Its contents are copied into the file `BUILD` in root of the nix output folder. The Label does not need to be named `BUILD`, but can be.<br><br>For common use cases we provide filegroups that expose certain files as targets:<br><br><dl>   <dt><code>:bin</code></dt>   <dd>Everything in the <code>bin/</code> directory.</dd>   <dt><code>:lib</code></dt>   <dd>All <code>.so</code>, <code>.dylib</code> and <code>.a</code> files that can be found in subdirectories of <code>lib/</code>.</dd>   <dt><code>:include</code></dt>   <dd>All <code>.h</code>, <code>.hh</code>, <code>.hpp</code> and <code>.hxx</code> files that can be found in subdirectories of <code>include/</code>.</dd> </dl><br><br>If you need different files from the nix package, write a `BUILD` file that globs them, see the [`build_file`](https://github.com/tweag/rules_nixpkgs/blob/master/README.md#nixpkgs_package-build_file) attribute of `nixpkgs_package` for an example. Specify at most one of `build_file` or `build_file_content`.   | <a href="https://bazel.build/concepts/labels">Label</a> | optional |  `None`  |
| <a id="nix_pkg.attr-build_file_content"></a>build_file_content |  Like `build_file`, but a string of the contents instead of a file name. Specify at most one of `build_file` or `build_file_content`.   | String | optional |  `""`  |
| <a id="nix_pkg.attr-nixopts"></a>nixopts |  Extra flags to pass when calling Nix. Note, this does not currently support location expansion.   | List of strings | optional |  `[]`  |
| <a id="nix_pkg.attr-repo"></a>repo |  The Nix repository to use. Equivalent to `repos = {"nixpkgs": repo}`. Specify at most one of `repo` or `repos`.   | <a href="https://bazel.build/concepts/labels">Label</a> | optional |  `None`  |
| <a id="nix_pkg.attr-repos"></a>repos |  The Nix repositories to use. The dictionary values represent the names of the `NIX_PATH` entries. For example, `repositories = { "@somerepo" : "myrepo" }` would replace all instances of `<myrepo>` in the Nix code by the path to the Nix repository `@somerepo`. You can provide multiple `NIX_PATH` entry names for a single repository as a colon (`:`) separated string. See the [relevant section in the nix manual](https://nixos.org/manual/nix/stable/command-ref/env-common.html#env-NIX_PATH) for more information. Specify at most one of `repo` or `repos`.   | <a href="https://bazel.build/rules/lib/core/dict">Dictionary: Label -> String</a> | optional |  `{}`  |

<a id="nix_pkg.file"></a>

### file

Configure and import a Nix package from a file. Overrides default imports of this package. May only be used on an isolated module extension or in the root module or rules_nixpkgs_core.

**Attributes**

| Name  | Description | Type | Mandatory | Default |
| :------------- | :------------- | :------------- | :------------- | :------------- |
| <a id="nix_pkg.file-name"></a>name |  Configure and import the package under this name instead of the attribute path. Other modules must pass this name to the `default` tag to refer to this package.   | <a href="https://bazel.build/concepts/labels#target-names">Name</a> | optional |  `""`  |
| <a id="nix_pkg.file-attr"></a>attr |  The attribute path of the package to configure and import. The attribute path is a sequence of attribute names separated by dots.   | String | required |  |
| <a id="nix_pkg.file-build_file"></a>build_file |  The file to use as the `BUILD` file for the external workspace generated for this package.<br><br>Its contents are copied into the file `BUILD` in root of the nix output folder. The Label does not need to be named `BUILD`, but can be.<br><br>For common use cases we provide filegroups that expose certain files as targets:<br><br><dl>   <dt><code>:bin</code></dt>   <dd>Everything in the <code>bin/</code> directory.</dd>   <dt><code>:lib</code></dt>   <dd>All <code>.so</code>, <code>.dylib</code> and <code>.a</code> files that can be found in subdirectories of <code>lib/</code>.</dd>   <dt><code>:include</code></dt>   <dd>All <code>.h</code>, <code>.hh</code>, <code>.hpp</code> and <code>.hxx</code> files that can be found in subdirectories of <code>include/</code>.</dd> </dl><br><br>If you need different files from the nix package, write a `BUILD` file that globs them, see the [`build_file`](https://github.com/tweag/rules_nixpkgs/blob/master/README.md#nixpkgs_package-build_file) attribute of `nixpkgs_package` for an example. Specify at most one of `build_file` or `build_file_content`.   | <a href="https://bazel.build/concepts/labels">Label</a> | optional |  `None`  |
| <a id="nix_pkg.file-build_file_content"></a>build_file_content |  Like `build_file`, but a string of the contents instead of a file name. Specify at most one of `build_file` or `build_file_content`.   | String | optional |  `""`  |
| <a id="nix_pkg.file-file"></a>file |  The file containing the Nix expression.   | <a href="https://bazel.build/concepts/labels">Label</a> | required |  |
| <a id="nix_pkg.file-file_deps"></a>file_deps |  Files required by the Nix expression.   | <a href="https://bazel.build/concepts/labels">List of labels</a> | optional |  `[]`  |
| <a id="nix_pkg.file-nixopts"></a>nixopts |  Extra flags to pass when calling Nix. Note, this does not currently support location expansion.   | List of strings | optional |  `[]`  |
| <a id="nix_pkg.file-repo"></a>repo |  The Nix repository to use. Equivalent to `repos = {"nixpkgs": repo}`. Specify at most one of `repo` or `repos`.   | <a href="https://bazel.build/concepts/labels">Label</a> | optional |  `None`  |
| <a id="nix_pkg.file-repos"></a>repos |  The Nix repositories to use. The dictionary values represent the names of the `NIX_PATH` entries. For example, `repositories = { "@somerepo" : "myrepo" }` would replace all instances of `<myrepo>` in the Nix code by the path to the Nix repository `@somerepo`. You can provide multiple `NIX_PATH` entry names for a single repository as a colon (`:`) separated string. See the [relevant section in the nix manual](https://nixos.org/manual/nix/stable/command-ref/env-common.html#env-NIX_PATH) for more information. Specify at most one of `repo` or `repos`.   | <a href="https://bazel.build/rules/lib/core/dict">Dictionary: Label -> String</a> | optional |  `{}`  |

<a id="nix_pkg.expr"></a>

### expr

Configure and import a Nix package from a Nix expression. Overrides default imports of this package. May only be used on an isolated module extension or in the root module or rules_nixpkgs_core.

**Attributes**

| Name  | Description | Type | Mandatory | Default |
| :------------- | :------------- | :------------- | :------------- | :------------- |
| <a id="nix_pkg.expr-name"></a>name |  Configure and import the package under this name instead of the attribute path. Other modules must pass this name to the `default` tag to refer to this package.   | <a href="https://bazel.build/concepts/labels#target-names">Name</a> | optional |  `""`  |
| <a id="nix_pkg.expr-attr"></a>attr |  The attribute path of the package to configure and import. The attribute path is a sequence of attribute names separated by dots.   | String | required |  |
| <a id="nix_pkg.expr-build_file"></a>build_file |  The file to use as the `BUILD` file for the external workspace generated for this package.<br><br>Its contents are copied into the file `BUILD` in root of the nix output folder. The Label does not need to be named `BUILD`, but can be.<br><br>For common use cases we provide filegroups that expose certain files as targets:<br><br><dl>   <dt><code>:bin</code></dt>   <dd>Everything in the <code>bin/</code> directory.</dd>   <dt><code>:lib</code></dt>   <dd>All <code>.so</code>, <code>.dylib</code> and <code>.a</code> files that can be found in subdirectories of <code>lib/</code>.</dd>   <dt><code>:include</code></dt>   <dd>All <code>.h</code>, <code>.hh</code>, <code>.hpp</code> and <code>.hxx</code> files that can be found in subdirectories of <code>include/</code>.</dd> </dl><br><br>If you need different files from the nix package, write a `BUILD` file that globs them, see the [`build_file`](https://github.com/tweag/rules_nixpkgs/blob/master/README.md#nixpkgs_package-build_file) attribute of `nixpkgs_package` for an example. Specify at most one of `build_file` or `build_file_content`.   | <a href="https://bazel.build/concepts/labels">Label</a> | optional |  `None`  |
| <a id="nix_pkg.expr-build_file_content"></a>build_file_content |  Like `build_file`, but a string of the contents instead of a file name. Specify at most one of `build_file` or `build_file_content`.   | String | optional |  `""`  |
| <a id="nix_pkg.expr-expr"></a>expr |  The Nix expression.   | String | required |  |
| <a id="nix_pkg.expr-file_deps"></a>file_deps |  Files required by the Nix expression.   | <a href="https://bazel.build/concepts/labels">List of labels</a> | optional |  `[]`  |
| <a id="nix_pkg.expr-nixopts"></a>nixopts |  Extra flags to pass when calling Nix. Note, this does not currently support location expansion.   | List of strings | optional |  `[]`  |
| <a id="nix_pkg.expr-repo"></a>repo |  The Nix repository to use. Equivalent to `repos = {"nixpkgs": repo}`. Specify at most one of `repo` or `repos`.   | <a href="https://bazel.build/concepts/labels">Label</a> | optional |  `None`  |
| <a id="nix_pkg.expr-repos"></a>repos |  The Nix repositories to use. The dictionary values represent the names of the `NIX_PATH` entries. For example, `repositories = { "@somerepo" : "myrepo" }` would replace all instances of `<myrepo>` in the Nix code by the path to the Nix repository `@somerepo`. You can provide multiple `NIX_PATH` entry names for a single repository as a colon (`:`) separated string. See the [relevant section in the nix manual](https://nixos.org/manual/nix/stable/command-ref/env-common.html#env-NIX_PATH) for more information. Specify at most one of `repo` or `repos`.   | <a href="https://bazel.build/rules/lib/core/dict">Dictionary: Label -> String</a> | optional |  `{}`  |


<!-- Generated with Stardoc: http://skydoc.bazel.build -->

Import packages from a local Flake.

<a id="rules_nixpkgs"></a>

## rules_nixpkgs

<pre>
rules_nixpkgs = use_extension("@rules_nixpkgs_core//extensions:rules_nixpkgs.bzl", "rules_nixpkgs")
rules_nixpkgs.flake_package(<a href="#rules_nixpkgs.flake_package-name">name</a>, <a href="#rules_nixpkgs.flake_package-build_file">build_file</a>, <a href="#rules_nixpkgs.flake_package-build_file_content">build_file_content</a>, <a href="#rules_nixpkgs.flake_package-fail_not_supported">fail_not_supported</a>,
                            <a href="#rules_nixpkgs.flake_package-nix_flake_file">nix_flake_file</a>, <a href="#rules_nixpkgs.flake_package-nix_flake_file_deps">nix_flake_file_deps</a>, <a href="#rules_nixpkgs.flake_package-nix_flake_lock_file">nix_flake_lock_file</a>, <a href="#rules_nixpkgs.flake_package-nixopts">nixopts</a>, <a href="#rules_nixpkgs.flake_package-output">output</a>,
                            <a href="#rules_nixpkgs.flake_package-package">package</a>, <a href="#rules_nixpkgs.flake_package-quiet">quiet</a>)
</pre>

Import packages from a local Flake as external repositories.


**TAG CLASSES**

<a id="rules_nixpkgs.flake_package"></a>

### flake_package

Import a globally unified Nix package from the default nixpkgs repository. May not be used on an isolated module extension.

**Attributes**

| Name  | Description | Type | Mandatory | Default |
| :------------- | :------------- | :------------- | :------------- | :------------- |
| <a id="rules_nixpkgs.flake_package-name"></a>name |  A unique name for this repository.   | <a href="https://bazel.build/concepts/labels#target-names">Name</a> | required |  |
| <a id="rules_nixpkgs.flake_package-build_file"></a>build_file |  The file to use as the BUILD file for this repository. See [`nixpkgs_package`](https://github.com/tweag/rules_nixpkgs/blob/master/README.md#nixpkgs_package-build_file) for more information.   | <a href="https://bazel.build/concepts/labels">Label</a> | optional |  `None`  |
| <a id="rules_nixpkgs.flake_package-build_file_content"></a>build_file_content |  Like `build_file`, but a string of the contents instead of a file name. See [`nixpkgs_package`](https://github.com/tweag/rules_nixpkgs/blob/master/README.md#nixpkgs_package-build_file_content) for more information.   | String | optional |  `""`  |
| <a id="rules_nixpkgs.flake_package-fail_not_supported"></a>fail_not_supported |  If set to `True` (default) this rule will fail on platforms which do not support Nix (e.g. Windows). If set to `False` calling this rule will succeed but no output will be generated.   | Boolean | optional |  `True`  |
| <a id="rules_nixpkgs.flake_package-nix_flake_file"></a>nix_flake_file |  Label to `flake.nix` that will be evaluated.   | <a href="https://bazel.build/concepts/labels">Label</a> | required |  |
| <a id="rules_nixpkgs.flake_package-nix_flake_file_deps"></a>nix_flake_file_deps |  Additional dependencies of `nix_flake_file` if any.   | <a href="https://bazel.build/concepts/labels">List of labels</a> | optional |  `[]`  |
| <a id="rules_nixpkgs.flake_package-nix_flake_lock_file"></a>nix_flake_lock_file |  Label to `flake.lock` that corresponds to `nix_flake_file`.   | <a href="https://bazel.build/concepts/labels">Label</a> | required |  |
| <a id="rules_nixpkgs.flake_package-nixopts"></a>nixopts |  Extra flags to pass when calling Nix. See [`nixpkgs_package`](https://github.com/tweag/rules_nixpkgs/blob/master/README.md#nixpkgs_package-nixopts) for more information.   | List of strings | optional |  `[]`  |
| <a id="rules_nixpkgs.flake_package-output"></a>output |  Nix derivation output to build (for example: `out`, `bin`, `dev`, `man`).   | String | optional |  `""`  |
| <a id="rules_nixpkgs.flake_package-package"></a>package |  Nix Flake package to make available.  The default package will be used if not specified.   | String | optional |  `""`  |
| <a id="rules_nixpkgs.flake_package-quiet"></a>quiet |  Whether to hide the output of the Nix command.   | Boolean | optional |  `False`  |


