load("@bazel_skylib//lib:unittest.bzl", "asserts", "unittest")

_CUE_TOOLCHAIN_TYPE = "@rules_cue//tools/cue:toolchain_type"

_CUE_RUNTIME_TOOLCHAIN_TYPE = "@rules_cue//tools/cue:runtime_toolchain_type"

ResolvedCUEToolchainInfo = provider(
    doc = "The CUE toolchain that Bazel resolved.",
    fields = ["cueinfo"],
)

def _cue_toolchain_impl(ctx):
    cueinfo = ctx.toolchains[_CUE_TOOLCHAIN_TYPE].cueinfo
    return [
        ResolvedCUEToolchainInfo(cueinfo = cueinfo),
        DefaultInfo(files = depset([cueinfo.tool])),
    ]

_cue_toolchain = rule(
    _cue_toolchain_impl,
    toolchains = [_CUE_TOOLCHAIN_TYPE],
)

def _cue_runtime_toolchain_impl(ctx):
    cueinfo = ctx.toolchains[_CUE_RUNTIME_TOOLCHAIN_TYPE].cueinfo
    return [
        ResolvedCUEToolchainInfo(cueinfo = cueinfo),
    ]

_cue_runtime_toolchain = rule(
    _cue_runtime_toolchain_impl,
    toolchains = [_CUE_RUNTIME_TOOLCHAIN_TYPE],
)

def _assert_cueinfo(env, cueinfo, *, what, repo):
    tool_repo = cueinfo.tool.owner.workspace_name
    asserts.true(
        env,
        tool_repo == repo or tool_repo.endswith("+" + repo) or tool_repo.endswith("~" + repo),
        "Expected the cue tool of {} to be provided by the repository '{}', got '{}'.".format(what, repo, cueinfo.tool.owner),
    )
    asserts.equals(
        env,
        expected = "bin/cue",
        actual = cueinfo.tool.owner.name,
        msg = "Expected the cue tool of {} to be named 'bin/cue'.".format(what),
    )

def _cue_toolchain_test_impl(ctx):
    env = unittest.begin(ctx)

    _assert_cueinfo(
        env,
        ctx.attr.exec_toolchain[ResolvedCUEToolchainInfo].cueinfo,
        what = "the resolved exec toolchain",
        repo = "nixpkgs_cue",
    )
    _assert_cueinfo(
        env,
        ctx.attr.runtime_toolchain[ResolvedCUEToolchainInfo].cueinfo,
        what = "the resolved runtime toolchain",
        repo = "nixpkgs_cue",
    )

    return unittest.end(env)

_cue_toolchain_test = unittest.make(
    _cue_toolchain_test_impl,
    attrs = {
        "exec_toolchain": attr.label(providers = [ResolvedCUEToolchainInfo]),
        "runtime_toolchain": attr.label(providers = [ResolvedCUEToolchainInfo]),
    },
)

def _cue_tool_test(*, name, cue):
    native.sh_test(
        name = name,
        srcs = ["cue-tool-test.sh"],
        data = [cue],
        args = ["$(rootpaths %s)" % cue],
    )

def cue_test_suite(name):
    _cue_toolchain(name = "cue-toolchain")
    _cue_runtime_toolchain(name = "cue-runtime-toolchain")
    _cue_toolchain_test(
        name = name,
        exec_toolchain = ":cue-toolchain",
        runtime_toolchain = ":cue-runtime-toolchain",
    )
    _cue_tool_test(name = name + "-tool", cue = ":cue-toolchain")
