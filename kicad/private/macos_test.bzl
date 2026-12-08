# SPDX-License-Identifier: Apache-2.0
"""Unit tests of the macOS KiCad.app check and the 3D model pins."""

load("@bazel_skylib//lib:unittest.bzl", "asserts", "unittest")
load(":extensions.bzl", "macos_app_problem")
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
