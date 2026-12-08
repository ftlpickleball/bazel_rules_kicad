# SPDX-License-Identifier: Apache-2.0
"""Unit tests of the macOS KiCad.app check, the 3D model pins and the symbol merge."""

load("@bazel_skylib//lib:unittest.bzl", "asserts", "unittest")
load(":extensions.bzl", "macos_app_problem", "merge_symbol_files")
load(":models.bzl", "models_pins")
load(":models_pins.bzl", "MODELS")
load(":models_pins_gitlab.bzl", "GITLAB_MODELS")

def _app_problem_impl(ctx):
    env = unittest.begin(ctx)
    asserts.equals(env, None, macos_app_problem("10.0.8", "10.0.8"))
    missing = macos_app_problem("10.0.8", None)
    asserts.true(env, "KiCad 10.0.8 is not installed" in missing, missing)
    asserts.true(env, "https://www.kicad.org/download/macos/" in missing, missing)
    asserts.true(env, "--repo_env=KICAD_APP" in missing, missing)
    wrong = macos_app_problem("9.0.9", "10.0.8")
    asserts.true(env, "KiCad.app is 10.0.8, but this build wants 9.0.9" in wrong, wrong)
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
