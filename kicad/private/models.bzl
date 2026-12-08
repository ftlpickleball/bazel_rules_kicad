# SPDX-License-Identifier: Apache-2.0
"""The `models` module extension: KiCad's 3D model libraries (issue #43)."""

load("@bazel_tools//tools/build_defs/repo:http.bzl", "http_archive")
load("@rules_bittorrent//:repo.bzl", "bittorrent_archive")
load(":extensions.bzl", "DEFAULT_KICAD_VERSION", "kicad_version")
load(":models_pins.bzl", "MODELS", "MODELS_BASE_URL", "MODELS_VERSION")
load(":models_pins_gitlab.bzl", "GITLAB_MODELS", "GITLAB_MODELS_VERSION")

_GITLAB_URL = "https://gitlab.com/kicad/libraries/kicad-packages3D/-/archive/{v}/kicad-packages3D-{v}.tar.gz?path={name}.3dshapes"

# Each 3D model library's repository holds <name>.3dshapes/; a published
# (BitTorrent) archive also holds LICENSE.md.
_MODELS_BUILD = """\
# The KiCad 3D model library {name}.
filegroup(
    name = "files",
    srcs = glob(["{name}.3dshapes/**"]) + {extra},
    visibility = ["//visibility:public"],
)
"""

def _kicad_models_hub_impl(rctx):
    lines = [
        "# One target per KiCad 3D model library. Each is an alias into the",
        "# library's own repository, which Bazel fetches only when a build",
        "# uses the target.",
    ]
    for name in rctx.attr.libraries:
        lines.append('alias(name = "%s", actual = "@kicad_models_%s//:files", visibility = ["//visibility:public"])' % (name, name))
    rctx.file("BUILD.bazel", "\n".join(lines) + "\n")

_kicad_models_hub = repository_rule(
    implementation = _kicad_models_hub_impl,
    attrs = {"libraries": attr.string_list(mandatory = True)},
)

def models_pins(version, overrides):
    """The libraries of a KiCad version and their integrity, overrides applied.

    Args:
      version: the KiCad version.
      overrides: dict from library name to integrity, from `models.library`.

    Returns:
      A struct: `source` ("torrent" or "gitlab") and `pins`, name to integrity.
    """
    if version == MODELS_VERSION:
        source, pins = "torrent", dict(MODELS)
    elif version == GITLAB_MODELS_VERSION:
        source, pins = "gitlab", dict(GITLAB_MODELS)
    else:
        source, pins = "gitlab", {}
    for name, integrity in overrides.items():
        if source == "torrent" and name not in pins:
            fail("models.library(%r): KiCad %s models come from published torrents, which have no %s" % (name, version, name))
        pins[name] = integrity
    return struct(source = source, pins = pins)

def _models_impl(mctx):
    version = DEFAULT_KICAD_VERSION
    overrides = {}
    for mod in mctx.modules:
        if not mod.is_root:
            continue
        if len(mod.tags.version) > 1:
            fail("models.version: the root module has %d tags; give one" % len(mod.tags.version))
        if mod.tags.version:
            version = mod.tags.version[0].version
        for lib in mod.tags.library:
            if lib.name in overrides:
                fail("models.library(%r) is given twice" % lib.name)
            overrides[lib.name] = lib.integrity
    version = kicad_version(mctx, version)
    m = models_pins(version, overrides)
    for name in sorted(m.pins.keys()):
        if m.source == "torrent":
            archive = name + ".3dshapes.tar.gz"
            bittorrent_archive(
                name = "kicad_models_" + name,
                uri = MODELS_BASE_URL + archive + ".torrent",
                file = archive,
                integrity = m.pins[name],
                build_file_content = _MODELS_BUILD.format(name = name, extra = '["LICENSE.md"]'),
                # At most 15 minutes in all, not rules_bittorrent's 200000 s: the
                # largest library takes seconds from the web seed. A rain that
                # hangs after a complete download costs one attempt (2 minutes);
                # rules_bittorrent 2.1.1 then checks the file and goes on
                # (https://github.com/filmil/bazel_rules_bt/issues/49).
                timeout = 900,
            )
        else:
            http_archive(
                name = "kicad_models_" + name,
                urls = [_GITLAB_URL.format(v = version, name = name)],
                integrity = m.pins[name],
                strip_prefix = "kicad-packages3D-%s-%s.3dshapes" % (version, name),
                type = "tar.gz",
                build_file_content = _MODELS_BUILD.format(name = name, extra = "[]"),
            )
    _kicad_models_hub(name = "kicad_models", libraries = sorted(m.pins.keys()))
    return mctx.extension_metadata(reproducible = True)

models = module_extension(
    implementation = _models_impl,
    doc = """KiCad's 3D model libraries, for `kicad_step(models = ...)`.

```starlark
models = use_extension("@hdlf_rules_kicad//kicad:models.bzl", "models")
use_repo(models, "kicad_models")
```

`@kicad_models` has one target per library, such as
`@kicad_models//:Resistor_SMD`. Each library is a repository of its own,
fetched only when a build uses it, and pinned by its archive's integrity.

The libraries follow the KiCad version (`models.version`, else the
`kicad` extension's default; `--repo_env=HDLF_KICAD_VERSION` wins over
both). 9.0.9's come over BitTorrent with rules_bittorrent, web-seeded from
bt.hdlfactory.com (`kicad/private/models_pins.bzl`). 10.0.8's are the
archives GitLab gives of each library alone
(`kicad/private/models_pins_gitlab.bzl`).

The root module can pin a library itself, or add one the defaults lack:

```starlark
models.library(name = "LED_SMD", integrity = "sha256-...")
```
""",
    tag_classes = {
        "version": tag_class(
            doc = "Picks the KiCad version of the libraries. Only the root module's tag counts.",
            attrs = {"version": attr.string(doc = "A KiCad version.", mandatory = True)},
        ),
        "library": tag_class(
            doc = "Pins a library: replaces the default pin, or adds a library. Root module only.",
            attrs = {
                "name": attr.string(doc = "The library, without `.3dshapes`.", mandatory = True),
                "integrity": attr.string(doc = "The archive's integrity, `sha256-<base64>`.", mandatory = True),
            },
        ),
    },
)
