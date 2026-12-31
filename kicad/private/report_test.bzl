# SPDX-License-Identifier: Apache-2.0
"""The test behind kicad_erc_test and kicad_drc_test."""

load(":run_tool.bzl", "HELPERS_TOOLCHAIN_TYPE")

_FORWARDED = [
    "applicable_licenses",
    "compatible_with",
    "exec_compatible_with",
    "exec_properties",
    "features",
    "tags",
    "target_compatible_with",
    "visibility",
]

FAIL_ON_DOC = """`"warning"` (the default) fails on any violation of severity error or
        warning. `"error"` fails only on violations of severity error; warnings
        still print. Unconnected items, schematic parity issues and
        `design_rules_not_loaded` fail either way. `"error"` takes no `expect`."""

# %s is the target's label.
EXPECT_FAIL_ON_ERROR = "%s: expect does not combine with fail_on = \"error\": a known-bad design must fail on its expected violation whatever its severity"

def check_fail_on(name, expect, fail_on):
    """Fails at load time on `expect` with `fail_on = "error"`.

    Args:
      name: the test's name.
      expect: the test's `expect`.
      fail_on: the test's `fail_on`.
    """
    if expect and fail_on == "error":
        fail(EXPECT_FAIL_ON_ERROR % name)

def forwarded_attrs(kwargs):
    """Returns the test's attributes that its report target also takes.

    They decide where and whether a target builds.

    Args:
      kwargs: the test macro's keyword arguments.

    Returns:
      A dict of those attributes.
    """
    return {k: kwargs[k] for k in _FORWARDED if k in kwargs}

def _rlocation_path(ctx, f):
    """Returns the file's path below TEST_SRCDIR.

    That is its repository's directory, then the path in the repository.
    """
    if f.short_path.startswith("../"):
        return f.short_path[3:]
    return ctx.workspace_name + "/" + f.short_path

def _report_test_impl(ctx):
    helpers = ctx.toolchains[HELPERS_TOOLCHAIN_TYPE].helpers
    exe = ctx.actions.declare_file(ctx.label.name)
    ctx.actions.symlink(
        output = exe,
        target_file = helpers.reportcheck.files_to_run.executable,
        is_executable = True,
    )
    env = {
        "REPORT": _rlocation_path(ctx, ctx.file.report),
        "REPORT_EXPECT": ctx.attr.expect,
    }
    if ctx.attr.fail_on == "error":
        if ctx.attr.expect:
            fail(EXPECT_FAIL_ON_ERROR % ctx.label)

        # Set only when not the default, so default tests keep their environment.
        env["REPORT_FAIL_ON"] = "error"
    if len(ctx.files.canary) > 1 or [f for f in ctx.files.canary if f.extension != "json"]:
        fail("%s: canary must be at most one .json report; it is %s" % (ctx.label, ctx.files.canary))
    if ctx.files.canary:
        env["CANARY_REPORT"] = _rlocation_path(ctx, ctx.files.canary[0])
    return [
        DefaultInfo(
            executable = exe,
            runfiles = ctx.runfiles(files = [ctx.file.report] + ctx.files.canary).merge(helpers.reportcheck.default_runfiles),
        ),
        RunEnvironmentInfo(environment = env),
    ]

raw_kicad_report_test = rule(
    implementation = _report_test_impl,
    test = True,
    doc = "Checks a KiCad ERC or DRC report. Use kicad_erc_test or kicad_drc_test.",
    attrs = {
        "report": attr.label(
            doc = "The report, in JSON.",
            allow_single_file = [".json"],
            mandatory = True,
        ),
        "expect": attr.string(
            doc = "Empty: no violations allowed. Else a violation type the report must have.",
        ),
        "fail_on": attr.string(
            doc = FAIL_ON_DOC,
            default = "warning",
            values = ["warning", "error"],
        ),
        "canary": attr.label(
            doc = "The DRC canary report, if any: it must have the canary rule's violation. " +
                  "A target with no files (a board without design rules) means no canary.",
            # Not [".json"]: that refuses a target with no files.
            allow_files = True,
        ),
    },
    toolchains = [HELPERS_TOOLCHAIN_TYPE],
)
