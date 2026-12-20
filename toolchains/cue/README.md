<!-- Generated with Stardoc: http://skydoc.bazel.build -->

<!-- Edit the docstring in `toolchains/cue/cue.bzl` and run `bazel run //docs:update-README.md` to change this repository's `README.md`. -->

Rules for importing a [CUE](https://cuelang.org) toolchain from Nixpkgs.

## Rules

* [nixpkgs_cue_configure](#nixpkgs_cue_configure)


# Reference documentation

<a id="#nixpkgs_cue_configure"></a>

### nixpkgs_cue_configure

<pre>
nixpkgs_cue_configure(<a href="#nixpkgs_cue_configure-name">name</a>, <a href="#nixpkgs_cue_configure-attribute_path">attribute_path</a>, <a href="#nixpkgs_cue_configure-repository">repository</a>, <a href="#nixpkgs_cue_configure-repositories">repositories</a>, <a href="#nixpkgs_cue_configure-nix_file">nix_file</a>, <a href="#nixpkgs_cue_configure-nix_file_deps">nix_file_deps</a>,
                      <a href="#nixpkgs_cue_configure-nix_file_content">nix_file_content</a>, <a href="#nixpkgs_cue_configure-nixopts">nixopts</a>, <a href="#nixpkgs_cue_configure-fail_not_supported">fail_not_supported</a>, <a href="#nixpkgs_cue_configure-quiet">quiet</a>, <a href="#nixpkgs_cue_configure-constraint_values">constraint_values</a>,
                      <a href="#nixpkgs_cue_configure-register">register</a>, <a href="#nixpkgs_cue_configure-rules_cue_repo_name">rules_cue_repo_name</a>)
</pre>

Use CUE toolchain from Nixpkgs.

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


#### Parameters

<table class="params-table">
<colgroup>
<col class="col-param" />
<col class="col-description" />
</colgroup>
<tbody>
<tr id="nixpkgs_cue_configure-name">
<td><code>name</code></td>
<td>

optional.
default is <code>"nixpkgs_cue"</code>

<p>

Unique name for the repository containing the `cue` tool. The toolchains are defined in the repository `<name>_toolchain`.

</p>
</td>
</tr>
<tr id="nixpkgs_cue_configure-attribute_path">
<td><code>attribute_path</code></td>
<td>

optional.
default is <code>"cue"</code>

<p>

The nixpkgs attribute path for the `cue` derivation to use.

</p>
</td>
</tr>
<tr id="nixpkgs_cue_configure-repository">
<td><code>repository</code></td>
<td>

optional.
default is <code>None</code>

<p>

A repository label identifying which Nixpkgs to use. Equivalent to `repositories = { "nixpkgs": ...}`.

</p>
</td>
</tr>
<tr id="nixpkgs_cue_configure-repositories">
<td><code>repositories</code></td>
<td>

optional.
default is <code>{}</code>

<p>

A dictionary mapping `NIX_PATH` entries to repository labels.

Setting it to
```
repositories = { "myrepo" : "//:myrepo" }
```
for example would replace all instances of `<myrepo>` in the called nix code by the path to the target `"//:myrepo"`. See the [relevant section in the nix manual](https://nixos.org/nix/manual/#env-NIX_PATH) for more information.

Specify one of `repository` or `repositories`.

</p>
</td>
</tr>
<tr id="nixpkgs_cue_configure-nix_file">
<td><code>nix_file</code></td>
<td>

optional.
default is <code>None</code>

<p>

A file containing an expression for a Nix derivation that provides `bin/cue`. Takes precedence over `attribute_path`.

</p>
</td>
</tr>
<tr id="nixpkgs_cue_configure-nix_file_deps">
<td><code>nix_file_deps</code></td>
<td>

optional.
default is <code>[]</code>

<p>

Dependencies of `nix_file` if any.

</p>
</td>
</tr>
<tr id="nixpkgs_cue_configure-nix_file_content">
<td><code>nix_file_content</code></td>
<td>

optional.
default is <code>None</code>

<p>

An expression for a Nix derivation that provides `bin/cue`. Takes precedence over `attribute_path`.

</p>
</td>
</tr>
<tr id="nixpkgs_cue_configure-nixopts">
<td><code>nixopts</code></td>
<td>

optional.
default is <code>[]</code>

</td>
</tr>
<tr id="nixpkgs_cue_configure-fail_not_supported">
<td><code>fail_not_supported</code></td>
<td>

optional.
default is <code>True</code>

<p>

See [`nixpkgs_package`](../../core/README.md#nixpkgs_package-fail_not_supported).

</p>
</td>
</tr>
<tr id="nixpkgs_cue_configure-quiet">
<td><code>quiet</code></td>
<td>

optional.
default is <code>False</code>

<p>

Whether to hide the output of the Nix command.

</p>
</td>
</tr>
<tr id="nixpkgs_cue_configure-constraint_values">
<td><code>constraint_values</code></td>
<td>

optional.
default is <code>None</code>

<p>

Constraints that the execution platform and the target platform must satisfy for Bazel to select the toolchains. Defaults to the CPU and OS of the host. The `@rules_nixpkgs_core//constraints:support_nix` constraint is always added.

</p>
</td>
</tr>
<tr id="nixpkgs_cue_configure-register">
<td><code>register</code></td>
<td>

optional.
default is <code>True</code>

<p>

Automatically register the generated toolchain if set to True.

</p>
</td>
</tr>
<tr id="nixpkgs_cue_configure-rules_cue_repo_name">
<td><code>rules_cue_repo_name</code></td>
<td>

optional.
default is <code>"rules_cue"</code>

<p>

The name of the rules_cue repository.

</p>
</td>
</tr>
</tbody>
</table>


