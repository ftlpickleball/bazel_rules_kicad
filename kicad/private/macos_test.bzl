# SPDX-License-Identifier: Apache-2.0
"""Unit tests of the macOS KiCad.app check, the 3D model pins and the symbol merge."""

load("@bazel_skylib//lib:unittest.bzl", "asserts", "unittest")
load(":extensions.bzl", "macos_app_check", "merge_symbol_files")
load(":models.bzl", "models_pins")
load(":models_pins.bzl", "MODELS")
load(":models_pins_gitlab.bzl", "GITLAB_MODELS")

def _app_problem_impl(ctx):
    env = unittest.begin(ctx)

    # Equal: runs, no warning.
    equal = macos_app_check("10.0.8", "10.0.8")
    asserts.false(env, equal.skip)
    asserts.equals(env, None, equal.message)

    # No app: skipped, says what to install.
    missing = macos_app_check("10.0.8", None)
    asserts.true(env, missing.skip)
    asserts.true(env, "KiCad 10.0.8 is not installed" in missing.message, missing.message)
    asserts.true(env, "https://www.kicad.org/download/macos/" in missing.message, missing.message)
    asserts.true(env, "--repo_env=KICAD_APP" in missing.message, missing.message)

    # Patch drift, either way: runs, with a warning.
    for want, found in [("10.0.8", "10.0.9"), ("10.0.9", "10.0.8")]:
        drift = macos_app_check(want, found)
        asserts.false(env, drift.skip, found)
        asserts.true(env, "KiCad.app is %s, but this build wants %s; same 10.0, so it runs" % (found, want) in drift.message, drift.message)

    # Minor or major mismatch, or an unreadable version: skipped.
    for want, found in [("10.0.8", "10.1.0"), ("9.0.9", "10.0.8"), ("10.0.8", "9.0.8"), ("10.0.8", "10"), ("10.0.8", "")]:
        wrong = macos_app_check(want, found)
        asserts.true(env, wrong.skip, found)
        asserts.true(env, "KiCad.app is %s, but this build wants %s. Install" % (found, want) in wrong.message, wrong.message)
    return unittest.end(env)

app_problem_test = unittest.make(_app_problem_impl)

def _models_pins_impl(ctx):
    env = unittest.begin(ctx)

    # Defaults follow the version, from their own pin file.
    m9 = models_pins("9.0.9", {})
    asserts.equals(env, "torrent", m9.source)
    asserts.equals(env, MODELS["LED_SMD"], m9.pins["LED_SMD"])
    m10 = models_pins("10.0.8", {})
    asserts.equals(env, "gitlab", m10.source)
    asserts.equals(env, GITLAB_MODELS["LED_SMD"], m10.pins["LED_SMD"])
    asserts.equals(env, sorted(MODELS.keys()), sorted(m10.pins.keys()))

    # An override replaces a default pin and adds a library.
    o = models_pins("10.0.8", {"LED_SMD": "sha256-x", "Mine": "sha256-y"})
    asserts.equals(env, "sha256-x", o.pins["LED_SMD"])
    asserts.equals(env, "sha256-y", o.pins["Mine"])
    asserts.equals(env, len(GITLAB_MODELS) + 1, len(o.pins))

    # A version with no defaults takes only the root module's pins.
    asserts.equals(env, {"Mine": "sha256-y"}, models_pins("10.0.9", {"Mine": "sha256-y"}).pins)
    return unittest.end(env)

models_pins_test = unittest.make(_models_pins_impl)

_HEAD = '(kicad_symbol_lib\n\t(version 20251024)\n\t(generator "kicad_symbol_editor")\n'

def _merge_symbols_impl(ctx):
    env = unittest.begin(ctx)
    a = _HEAD + '\t(symbol "A"\n\t\t(x 1)\n\t)\n)\n'
    b = _HEAD + '\t(symbol "B"\n\t\t(extends "A")\n\t)\n)\n'
    asserts.equals(
        env,
        _HEAD + '\t(symbol "A"\n\t\t(x 1)\n\t)\n\t(symbol "B"\n\t\t(extends "A")\n\t)\n)\n',
        merge_symbol_files([a, b]),
    )
    return unittest.end(env)

# KiCad 10's one-file-per-symbol libraries merge into one KiCad 9 style file.
merge_symbols_test = unittest.make(_merge_symbols_impl)
