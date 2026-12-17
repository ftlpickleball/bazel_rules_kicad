# SPDX-License-Identifier: Apache-2.0
"""The `kicad` module extension: the prebuilt KiCad toolchain (spec H2, H4)."""

# The Linux x86_64 KiCad trees, by the version kicad-cli reports. Each is
# the official lite AppImage of that version, unpacked without running it.
# 9.0.9 comes prepacked as a reproducible tarball (see
# tools/mirror/README.md). Later versions are KiCad's own AppImage tarball,
# whose DwarFS image dwarfsextract unpacks at fetch time.
_KICAD = {
    "9.0.9": struct(
        urls = ["https://github.com/filmil/bazel_rules_kicad/releases/download/prebuilt-kicad-9.0.9.1/kicad-9.0.9.1-linux-x86_64.tar.xz"],
        sha256 = "7f570bd2161a2dbdd0dca9ef7ba0ab751d422b379c6209385491ecc047f93bff",
        strip_prefix = "kicad-9.0.9.1-linux-x86_64",
        appimage = None,
    ),
    "10.0.8": struct(
        urls = ["https://kicad-downloads.s3.cern.ch/appimage/stable/kicad-10.0.8-x86_64-lite.AppImage.tar"],
        sha256 = "abb59cee9f9782736c1b9a92e3ab08b31320ee01d72a6f9442a07fdef71b87d0",
        strip_prefix = "",
        appimage = "kicad-10.0.8-x86_64-lite.AppImage",
    ),
    "10.0.9": struct(
        urls = ["https://kicad-downloads.s3.cern.ch/appimage/stable/kicad-10.0.9-x86_64-lite.AppImage.tar"],
        sha256 = "3a6e39b5031b4a144ae78f0fa4bbccb4aa347e8cb5d568f757faa14bc3379133",
        strip_prefix = "",
        appimage = "kicad-10.0.9-x86_64-lite.AppImage",
    ),
}

DEFAULT_KICAD_VERSION = "9.0.9"

# DwarFS's static dwarfs-universal, which runs dwarfsextract. It reads the
# AppImage's DwarFS image; nothing from the AppImage runs.
_DWARFS = struct(
    urls = ["https://github.com/mhx/dwarfs/releases/download/v0.15.10/dwarfs-universal-0.15.10-Linux-x86_64"],
    sha256 = "197ca64cd0e6d3a84b76991bdf237d24aaeaee148821a27743b39e10e7c57c1a",
)

# What a fetched AppImage tree leaves out, as tools/kicad_prebuilt does:
# the libraries come from @kicad_libs; the rules read none of the rest.
_APPIMAGE_DROP = ["footprints", "symbols", "demos", "internat"]

# On macOS, KiCad is the host's own install: KiCad ships a signed, notarized
# app, and no archive that a build can fetch at a useful size.
_MACOS_APP_DEFAULT = "/Applications/KiCad/KiCad.app"
_MACOS_DOWNLOAD = "https://www.kicad.org/download/macos/"

# Freerouting, the autorouter of kicad_autoroute: its jar, which runs on
# rules_java's JDK 25. This repository's release mirrors it; Freerouting's
# own release is second. (The native CLI of the same release crashes when
# it routes, so the jar it is.)
FREEROUTING_VERSION = "2.5.0"

_FREEROUTING = struct(
    urls = [
        "https://github.com/filmil/bazel_rules_kicad/releases/download/mirror-freerouting-2.5.0-jar/freerouting-2.5.0.jar",
        "https://github.com/freerouting/freerouting/releases/download/v2.5.0/freerouting-2.5.0.jar",
    ],
    sha256 = "f6f51bb02245e8e717f9359bd260cc9c5c0b1bc0acc8b7cb2cd5b8ffeb5de3c7",
)

# KiCad's symbol and footprint libraries, by KiCad version. GitLab makes
# these archives on demand, so its bytes may change: where this
# repository's release mirrors them, it is first. 3D models are not here: they are
# several GB (issue #11 notes), and come in their own repositories.
_LIBS = {
    "10.0.9": {
        "symbols": struct(
            urls = ["https://gitlab.com/kicad/libraries/kicad-symbols/-/archive/10.0.9/kicad-symbols-10.0.9.tar.gz"],
            sha256 = "a3388fa53de46218ef30f793f03fa06f459b5e474999d4dcb534c70ca23b23c4",
            strip_prefix = "kicad-symbols-10.0.9",
        ),
        "footprints": struct(
            urls = ["https://gitlab.com/kicad/libraries/kicad-footprints/-/archive/10.0.9/kicad-footprints-10.0.9.tar.gz"],
            sha256 = "5ac3610ab9474c6409e63a2c235fcc7028c104213c0b77a74315497c96775635",
            strip_prefix = "kicad-footprints-10.0.9",
        ),
    },
    "10.0.8": {
        "symbols": struct(
            urls = ["https://gitlab.com/kicad/libraries/kicad-symbols/-/archive/10.0.8/kicad-symbols-10.0.8.tar.gz"],
            sha256 = "f7fc4be38bd21ff97fa7532dd61b98600981d66986a7958d5a7c274bc435250c",
            strip_prefix = "kicad-symbols-10.0.8",
        ),
        "footprints": struct(
            urls = ["https://gitlab.com/kicad/libraries/kicad-footprints/-/archive/10.0.8/kicad-footprints-10.0.8.tar.gz"],
            sha256 = "94d712756d3129df9886fd005a69669973a31865827eadf762722eeefcdb1763",
            strip_prefix = "kicad-footprints-10.0.8",
        ),
    },
    "9.0.9": {
        "symbols": struct(
            urls = [
                "https://github.com/filmil/bazel_rules_kicad/releases/download/prebuilt-kicad-libs-9.0.9/kicad-symbols-9.0.9.tar.gz",
                "https://gitlab.com/kicad/libraries/kicad-symbols/-/archive/9.0.9/kicad-symbols-9.0.9.tar.gz",
            ],
            sha256 = "06ef18935edb5aab03708006a37753c607ef2dcd735a8abdf36d816523696516",
            strip_prefix = "kicad-symbols-9.0.9",
        ),
        "footprints": struct(
            urls = [
                "https://github.com/filmil/bazel_rules_kicad/releases/download/prebuilt-kicad-libs-9.0.9/kicad-footprints-9.0.9.tar.gz",
                "https://gitlab.com/kicad/libraries/kicad-footprints/-/archive/9.0.9/kicad-footprints-9.0.9.tar.gz",
            ],
            sha256 = "f36f804056ebbe36e7fb53e897d20e905c6b5863f7cff43cceccdf54492f7d9a",
            strip_prefix = "kicad-footprints-9.0.9",
        ),
    },
}

# The AppImage ships no fonts, and its fonts.conf names host directories.
# KiCad's own stroke font is built in; outline (TTF) text needs these.
_FONTS = struct(
    urls = ["https://github.com/dejavu-fonts/dejavu-fonts/releases/download/version_2_37/dejavu-fonts-ttf-2.37.tar.bz2"],
    sha256 = "fa9ca4d13871dd122f61258a80d01751d603b4d3ee14095d65453b4e846e17d7",
    strip_prefix = "dejavu-fonts-ttf-2.37",
)

# fontconfig reads only this: the fonts above, found relative to this file,
# and a cache under XDG_CACHE_HOME, which run_tool points inside the action.
_FONTS_CONF = """<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
<fontconfig>
  <dir prefix="relative">fonts/ttf</dir>
  <cachedir prefix="xdg">fontconfig</cachedir>
</fontconfig>
"""

# The toolchains, one per host KiCad runs on. Each points into a repository
# of its own, which Bazel fetches only when it picks the toolchain.
_HUB_BUILD = """# Generated by the kicad module extension of hdlf_rules_kicad.
toolchain(
    name = "kicad",
    exec_compatible_with = [
        "@platforms//os:linux",
        "@platforms//cpu:x86_64",
    ],
    target_settings = ["@hdlf_rules_kicad//kicad/toolchains:stub_off"],
    toolchain = "@kicad_linux_x86_64//:kicad_impl",
    toolchain_type = "@hdlf_rules_kicad//kicad:toolchain_type",
)

toolchain(
    name = "kicad_macos",
    exec_compatible_with = ["@platforms//os:macos"],
    target_settings = ["@hdlf_rules_kicad//kicad/toolchains:stub_off"],
    toolchain = "@kicad_macos//:kicad_impl",
    toolchain_type = "@hdlf_rules_kicad//kicad:toolchain_type",
)
"""

_LINUX_BUILD = """# Generated by the kicad module extension of hdlf_rules_kicad.
load("@hdlf_rules_kicad//kicad/private:kicad_toolchain.bzl", "kicad_toolchain")

kicad_toolchain(
    name = "kicad_impl",
    data = glob(["kicad/**"], allow_empty = False),
    fonts = glob(["fonts/ttf/*.ttf"]),
    fonts_conf = "fonts.conf",
    kicad_cli = "kicad/bin/kicad-cli",
    kicad_python = "{python}",
    version = "{version}",
    visibility = ["//visibility:public"],
)
"""

# The parts of KiCad.app that kicad-cli and KiCad's Python read. The app's
# own libraries, 3D models and help stay out: they are GBs of inputs.
_MACOS_BUILD = """# Generated by the kicad module extension of hdlf_rules_kicad.
load("@hdlf_rules_kicad//kicad/private:kicad_toolchain.bzl", "kicad_toolchain")

kicad_toolchain(
    name = "kicad_impl",
    data = glob([
        "KiCad.app/Contents/Info.plist",
        "KiCad.app/Contents/MacOS/**",
        "KiCad.app/Contents/Frameworks/**",
        "KiCad.app/Contents/PlugIns/**",
        "KiCad.app/Contents/Resources/**",
        "KiCad.app/Contents/SharedSupport/resources/**",
        "KiCad.app/Contents/SharedSupport/schemas/**",
        "KiCad.app/Contents/SharedSupport/scripting/**",
        "KiCad.app/Contents/SharedSupport/template/**",
    ], allow_empty = False),
    fonts = glob(["fonts/ttf/*.ttf"]),
    fonts_conf = "fonts.conf",
    kicad_cli = "KiCad.app/Contents/MacOS/kicad-cli",
    kicad_python = "KiCad.app/Contents/Frameworks/Python.framework/Versions/Current/bin/python3",
    version = "{version}",
    visibility = ["//visibility:public"],
)
"""

# No usable KiCad.app: the toolchain is incompatible, so every target that
# runs KiCad is skipped rather than failed.
_MACOS_MISSING_BUILD = """# Generated by the kicad module extension of hdlf_rules_kicad.
# {reason}
load("@hdlf_rules_kicad//kicad/private:kicad_toolchain.bzl", "kicad_toolchain")

kicad_toolchain(
    name = "kicad_impl",
    fonts_conf = "missing",
    kicad_cli = "missing",
    target_compatible_with = ["@platforms//:incompatible"],
    version = "{version}",
    visibility = ["//visibility:public"],
)
"""

def _fetch_fonts(rctx):
    rctx.download_and_extract(
        url = _FONTS.urls,
        sha256 = _FONTS.sha256,
        stripPrefix = _FONTS.strip_prefix,
        output = "fonts",
    )
    rctx.file("fonts.conf", _FONTS_CONF)

def _remove_outside_links(rctx, top):
    """Deletes the links under top that a glob fails on.

    Those that dangle, point outside top, or point at a directory above
    themselves (a loop).
    """
    root = str(rctx.path(top).realpath)
    stack = [rctx.path(top)]

    # Starlark has no while loop; the bound is far above any KiCad tree.
    for _ in range(1000000):
        if not stack:
            return
        d = stack.pop()
        dreal = str(d.realpath)
        for p in d.readdir():
            if not p.exists:
                rctx.delete(p)
                continue
            real = str(p.realpath)
            is_link = real != dreal + "/" + p.basename
            if real != root and not real.startswith(root + "/"):
                rctx.delete(p)
            elif is_link and p.is_dir and (dreal == real or dreal.startswith(real + "/")):
                rctx.delete(p)
            elif p.is_dir and not is_link:
                stack.append(p)
    fail("%s: too many directories" % top)

def _unpack_appimage(rctx, k):
    rctx.download_and_extract(url = k.urls, sha256 = k.sha256, output = "appimage")
    rctx.download(url = _DWARFS.urls, sha256 = _DWARFS.sha256, output = "dwarfs-universal", executable = True)

    # dwarfsextract writes into an existing directory only.
    rctx.file("kicad/.extract", "")
    res = rctx.execute([
        "./dwarfs-universal",
        "--tool=dwarfsextract",
        "--input=appimage/" + k.appimage,
        "--image-offset=auto",
        "--output=kicad",
    ])
    if res.return_code != 0:
        fail("dwarfsextract of %s failed (%d):\n%s" % (k.appimage, res.return_code, res.stderr))
    rctx.delete("kicad/.extract")
    rctx.delete("appimage")
    rctx.delete("dwarfs-universal")
    for d in _APPIMAGE_DROP:
        p = "kicad/share/kicad/" + d
        if not rctx.path(p).exists:
            fail("the AppImage of KiCad %s has no share/kicad/%s" % (rctx.attr.version, d))
        rctx.delete(p)

def _kicad_linux_repo_impl(rctx):
    k = _KICAD[rctx.attr.version]
    if k.appimage:
        _unpack_appimage(rctx, k)
    else:
        rctx.download_and_extract(
            url = k.urls,
            sha256 = k.sha256,
            stripPrefix = k.strip_prefix,
            output = "kicad",
        )
    _remove_outside_links(rctx, "kicad")
    pythons = [p.basename for p in rctx.path("kicad/bin").readdir() if p.basename.startswith("python3.")]
    if len(pythons) != 1:
        fail("KiCad %s: want one kicad/bin/python3.N, found %s" % (rctx.attr.version, sorted(pythons)))
    _fetch_fonts(rctx)
    rctx.file("BUILD.bazel", _LINUX_BUILD.format(
        version = rctx.attr.version,
        python = "kicad/bin/" + pythons[0],
    ))

_kicad_linux_repo = repository_rule(
    implementation = _kicad_linux_repo_impl,
    attrs = {"version": attr.string(mandatory = True)},
)

def _major_minor(v):
    parts = v.split(".")
    if len(parts) < 2 or not parts[0].isdigit() or not parts[1].isdigit():
        return None
    return (parts[0], parts[1])

def macos_app_check(version, found):
    """Whether a KiCad.app serves this build, and what to tell the user.

    Same major.minor serves it; a patch difference only warns.

    Args:
      version: the KiCad version the build wants.
      found: the app's CFBundleShortVersionString, or None when there is no app.

    Returns:
      A struct: `skip`, True when KiCad targets are skipped, and `message`,
      a warning for the user or None.
    """
    if found == None:
        return struct(skip = True, message = "KiCad %s is not installed. Install it from %s, or point --repo_env=KICAD_APP at a KiCad.app." % (version, _MACOS_DOWNLOAD))
    if found == version:
        return struct(skip = False, message = None)
    want = _major_minor(version)
    if want == None or want != _major_minor(found):
        return struct(skip = True, message = "KiCad.app is %s, but this build wants %s. Install KiCad %s from %s." % (found, version, version, _MACOS_DOWNLOAD))
    return struct(skip = False, message = "KiCad.app is %s, but this build wants %s; same %s.%s, so it runs. Results may differ from Linux, which runs %s." % (found, version, want[0], want[1], version))

def _plist_version(rctx, plist):
    res = rctx.execute(["/usr/bin/plutil", "-extract", "CFBundleShortVersionString", "raw", "-o", "-", str(plist)])
    if res.return_code != 0:
        fail("cannot read the version from %s: %s" % (plist, res.stderr))
    return res.stdout.strip()

def _kicad_macos_repo_impl(rctx):
    app = rctx.getenv("KICAD_APP") or _MACOS_APP_DEFAULT
    plist = rctx.path(app + "/Contents/Info.plist")
    rctx.watch(plist)
    found = None
    if rctx.os.name.startswith("mac") and plist.exists:
        found = _plist_version(rctx, plist)
    check = macos_app_check(rctx.attr.version, found)
    if check.skip:
        # buildifier: disable=print
        print("WARNING: hdlf_rules_kicad: %s Targets that run KiCad are skipped." % check.message)
        rctx.file("missing", "", executable = True)
        rctx.file("BUILD.bazel", _MACOS_MISSING_BUILD.format(version = rctx.attr.version, reason = check.message))
        return
    if check.message:
        # buildifier: disable=print
        print("WARNING: hdlf_rules_kicad: %s" % check.message)
    rctx.symlink(app, "KiCad.app")
    _fetch_fonts(rctx)
    rctx.file("BUILD.bazel", _MACOS_BUILD.format(version = rctx.attr.version))

_kicad_macos_repo = repository_rule(
    implementation = _kicad_macos_repo_impl,
    attrs = {"version": attr.string(mandatory = True)},
)

def _kicad_toolchains_repo_impl(rctx):
    rctx.file("BUILD.bazel", _HUB_BUILD)
    rctx.file("version.bzl", '"""The KiCad version of this build."""\n\nKICAD_VERSION = "%s"\n' % rctx.attr.version)

_kicad_toolchains_repo = repository_rule(
    implementation = _kicad_toolchains_repo_impl,
    attrs = {"version": attr.string(mandatory = True)},
)

_LIBS_BUILD = """# Generated by the kicad module extension of hdlf_rules_kicad.
load("@hdlf_rules_kicad//kicad:defs.bzl", "kicad_library")

package(default_visibility = ["//visibility:public"])

# The KiCad {version} symbol and footprint libraries.
kicad_library(
    name = "standard",
    deps = [
        ":footprints",
        ":symbols",
    ],
)

kicad_library(
    name = "symbols",
    symbols = glob(["symbols/*.kicad_sym"], allow_empty = False),
)

kicad_library(
    name = "footprints",
    footprints = glob(["footprints/*.pretty/*.kicad_mod"], allow_empty = False),
)
"""

def merge_symbol_files(texts):
    """One library from the texts of a KiCad 10 .kicad_symdir's files.

    Args:
      texts: each file's text: a header, its (symbol ...), then ")".

    Returns:
      The header of the first, every symbol, and ")".
    """
    header = None
    bodies = []
    for t in texts:
        i = t.find("\n\t(symbol ")
        j = t.rstrip().rfind(")")
        if i < 0 or j < i:
            fail("not a one-symbol KiCad library: %r" % t[:80])
        if header == None:
            header = t[:i + 1]
        bodies.append(t[i + 1:j].rstrip("\n") + "\n")
    if header == None:
        fail("empty .kicad_symdir")
    return header + "".join(bodies) + ")\n"

def _merge_symdir(rctx, d):
    """Writes <lib>.kicad_sym from <lib>.kicad_symdir, as KiCad's installer does.

    One file per library keeps @kicad_libs at hundreds of files, not tens of thousands.
    """
    files = sorted([p for p in d.readdir() if p.basename.endswith(".kicad_sym")], key = lambda p: p.basename)
    lib = d.basename[:-len(".kicad_symdir")]
    rctx.file("symbols/%s.kicad_sym" % lib, merge_symbol_files([rctx.read(p) for p in files]))
    rctx.delete(d)

def _kicad_libs_repo_impl(rctx):
    libs = _LIBS[rctx.attr.version]
    for kind in ("symbols", "footprints"):
        lib = libs[kind]
        rctx.download_and_extract(
            url = lib.urls,
            sha256 = lib.sha256,
            stripPrefix = lib.strip_prefix,
            output = kind,
        )

    for d in rctx.path("symbols").readdir():
        if d.basename.endswith(".kicad_symdir"):
            _merge_symdir(rctx, d)
    rctx.file("BUILD.bazel", _LIBS_BUILD.format(version = rctx.attr.version))

_kicad_libs_repo = repository_rule(
    implementation = _kicad_libs_repo_impl,
    attrs = {"version": attr.string(mandatory = True)},
)

def _freerouting_repo_impl(rctx):
    rctx.download(
        url = _FREEROUTING.urls,
        sha256 = _FREEROUTING.sha256,
        output = "freerouting.jar",
    )
    rctx.file("BUILD.bazel", """# Generated by the kicad module extension of hdlf_rules_kicad.
# Freerouting {version}, for kicad_autoroute.
exports_files(["freerouting.jar"], visibility = ["//visibility:public"])
""".format(version = FREEROUTING_VERSION))

_freerouting_repo = repository_rule(implementation = _freerouting_repo_impl)

def kicad_version(mctx, version):
    """The KiCad version: --repo_env=HDLF_KICAD_VERSION wins over the root module's tag.

    Args:
      mctx: the module extension's context.
      version: the version the root module's tag picks, or the default.

    Returns:
      The version string.
    """
    return mctx.getenv("HDLF_KICAD_VERSION") or version

def _kicad_impl(mctx):
    version = DEFAULT_KICAD_VERSION
    for mod in mctx.modules:
        if mod.is_root and mod.tags.toolchain:
            if len(mod.tags.toolchain) > 1:
                fail("kicad.toolchain: the root module has %d tags; give one" % len(mod.tags.toolchain))
            version = mod.tags.toolchain[0].version
    version = kicad_version(mctx, version)
    if version not in _KICAD:
        fail("hdlf_rules_kicad has no prebuilt KiCad %s; it has %s" % (version, sorted(_KICAD.keys())))
    if version not in _LIBS:
        fail("hdlf_rules_kicad has no pinned libraries for KiCad %s" % version)
    _kicad_toolchains_repo(name = "kicad_toolchains", version = version)
    _kicad_linux_repo(name = "kicad_linux_x86_64", version = version)
    _kicad_macos_repo(name = "kicad_macos", version = version)
    _kicad_libs_repo(name = "kicad_libs", version = version)
    _freerouting_repo(name = "freerouting")
    return mctx.extension_metadata(reproducible = True)

kicad = module_extension(
    implementation = _kicad_impl,
    doc = """The prebuilt KiCad toolchain.

hdlf_rules_kicad registers it, so a user needs nothing to get KiCad
""" + DEFAULT_KICAD_VERSION + """. The extension also makes `@kicad_libs`, KiCad's symbol and
footprint libraries of the same version: `@kicad_libs//:standard`,
`:symbols` and `:footprints`, each a `kicad_library`. Bring it in with
`use_repo(kicad, "kicad_libs")`.

The extension also makes `@freerouting`, Freerouting's jar, which the
registered Freerouting toolchain of `kicad_autoroute` runs; it is
fetched only when a build routes a board.

KiCad's 3D model libraries come from a second extension, `models` in
`@hdlf_rules_kicad//kicad:models.bzl`.

The root module can pick another
version that hdlf_rules_kicad has a prebuilt for (9.0.9, 10.0.8, 10.0.9);
`--repo_env=HDLF_KICAD_VERSION` wins over the tag:

```starlark
kicad = use_extension("@hdlf_rules_kicad//kicad:extensions.bzl", "kicad")
kicad.toolchain(version = "10.0.8")
```

On macOS the toolchain is the host's KiCad.app: `/Applications/KiCad/KiCad.app`,
or the path in `--repo_env=KICAD_APP`. Its major.minor must be the
build's; a patch difference runs with a warning. Otherwise a warning says
what to install, and every target that runs KiCad is skipped.
""",
    tag_classes = {
        "toolchain": tag_class(
            doc = "Picks the KiCad version. Only the root module's tag counts.",
            attrs = {"version": attr.string(
                doc = "A KiCad version that hdlf_rules_kicad has a prebuilt for.",
                default = DEFAULT_KICAD_VERSION,
            )},
        ),
    },
)
