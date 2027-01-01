#!/usr/bin/env python3
"""Compiles our own small web templates of the Godot engine (release, no threads).

    python3 tools/engine/build_web.py check
    python3 tools/engine/build_web.py build 2d --source ../godot-4.7.2 --work /big/disk/webengine
    python3 tools/engine/build_web.py build 3d --source ... --work ... --dry-run     (prints the command, runs nothing)

What is left out stands in profiles.json, each line with its reason. The result is a zip like the official
web_nothreads_release.zip and a small json beside it (size, commit, switches). README.md has the whole way.
Needs Python 3.8, scons and Emscripten; nothing is downloaded and nothing is installed.
"""
import argparse, gzip, hashlib, json, os, re, shutil, subprocess, sys, zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
PROFILES = HERE / "profiles.json"
OUT = HERE.parent / "web"
NAMES = ("2d", "3d")
# The compiler the official template of this engine version names when it starts.
EMSCRIPTEN = {"4.7.2": "4.0.20"}
NEEDS_GB = {"disk": 4, "memory": 5}


class Stop(Exception):
    """Something is missing; the text says what to do."""


def load_profiles(path=PROFILES):
    return json.loads(Path(path).read_text(encoding="utf-8"))


def merged(profiles, name):
    """The common part and the part of one template as (switches, classes)."""
    switches, classes = {}, []
    for part in (profiles["common"], profiles[name]):
        for key, (value, _why) in part["switches"].items():
            switches[key] = value
        for module in part["modules_off"]:
            switches["module_%s_enabled" % module] = "no"
        for group in part["classes_off"]:
            classes += group["names"]
    return switches, sorted(set(classes))


def also_gone(profiles, name):
    """Words that name no class of the engine and still need a module that is out."""
    said = [s for part in (profiles["common"], profiles[name]) for s in part["modules_off"].values()]
    return sorted(word for s in said if not isinstance(s, str) for word in s[1])


def command(name, profile_file, scons=("scons",), jobs=2, optimize="size", lto="thin", profiles=None, link_map=""):
    """The exact call of scons, as a list."""
    switches, _ = merged(profiles or load_profiles(), name)
    link = "-Wl,--thinlto-jobs=%d" % jobs if lto == "thin" else ""
    if link_map:
        link = (link + " -Wl,-Map=" + link_map).strip()
    line = [*scons, "-j%d" % jobs, "platform=web", "target=template_release"]
    line += ["%s=%s" % pair for pair in switches.items()]
    line += ["optimize=" + optimize, "lto=" + lto, "scu_build=yes", "progress=no", "warnings=no"]
    line += ["build_profile=" + str(profile_file)]
    if link:
        line.append("linkflags=" + link)
    return line


def engine_version(source):
    text = (Path(source) / "version.py").read_text(encoding="utf-8")
    get = lambda key: re.search(r'^%s\s*=\s*"?([^"\n]+)"?' % key, text, re.M).group(1)
    number = "%s.%s" % (get("major"), get("minor"))
    if get("patch") != "0":
        number += "." + get("patch")
    return number, get("status")


def commit_of(source):
    made = subprocess.run(["git", "-C", str(source), "rev-parse", "HEAD"], capture_output=True, text=True)
    return made.stdout.strip() if made.returncode == 0 else "unknown"


def find_tools(scons_arg="", emsdk_arg=""):
    """(call of scons, folder of emcc, what is missing in plain words)."""
    missing = []
    scons = scons_arg or shutil.which("scons") or ""
    if not scons:
        missing.append("scons: python3 -m venv tools && tools/bin/pip install scons, then --scons tools/bin/scons")
    emsdk = emsdk_arg or os.environ.get("EMSDK", "")
    emcc = Path(emsdk) / "upstream" / "emscripten" / "emcc" if emsdk else Path(shutil.which("emcc") or "")
    if not emcc.is_file():
        want = EMSCRIPTEN["4.7.2"]
        missing.append("Emscripten: git clone https://github.com/emscripten-core/emsdk, in it ./emsdk install %s "
                       "and ./emsdk activate %s, then --emsdk <that folder>" % (want, want))
    return scons, emcc.parent, missing


def environment(emcc_folder, jobs):
    env = dict(os.environ)
    root = emcc_folder.parent.parent
    nodes = sorted((root / "node").glob("*/bin")) if (root / "node").is_dir() else []
    env["PATH"] = os.pathsep.join([str(emcc_folder), *map(str, nodes), env.get("PATH", "")])
    if (root / ".emscripten").is_file():
        env["EM_CONFIG"] = str(root / ".emscripten")
    env["BINARYEN_CORES"] = str(jobs)
    env["BUILD_NAME"] = "blueprint"
    return env


def compiler_version(emcc_folder, env):
    made = subprocess.run([str(emcc_folder / "emcc"), "--version"], capture_output=True, text=True, env=env)
    found = re.search(r"(\d+\.\d+\.\d+)", made.stdout)
    if not found:
        raise Stop("emcc does not start: " + (made.stderr.strip().splitlines() or ["no answer"])[-1])
    return found.group(1)


def copy_source(source, target):
    """A copy of its own, so that the source folder stays clean. Kept between runs: only changes are compiled."""
    if (target / "SConstruct").is_file():
        return False
    skip = shutil.ignore_patterns(".git", "bin", "*.o", "*.a", "__pycache__", ".sconsign*", "*.gen.*", "scu")
    shutil.copytree(source, target, ignore=skip, symlinks=True)
    (target / ".git").mkdir(exist_ok=True)   # the engine reads its commit from here and says it when a game starts
    (target / ".git" / "HEAD").write_text(commit_of(source) + "\n")
    return True


def edit(profiles, name, copy):
    """Small changes in the copy of the source. A newer engine may not have the line any more: then it is only said."""
    done = []
    for one in profiles["common"].get("edits", []) + profiles[name].get("edits", []):
        file = copy / one["file"]
        text = file.read_text(encoding="utf-8") if file.is_file() else ""
        ours = one["new"] + "  // changed by tools/engine"
        if one["old"] in text:
            file.write_text(text.replace(one["old"], ours), encoding="utf-8")
        if one["old"] in text or ours in text:
            done.append(one["file"])
        else:
            print("note: %s has no line \"%s\" any more; built without this change (%s)" % (one["file"], one["old"], one["why"]))
    return done


def quicken(profiles, name, copy, off=False):
    """The folders under "fast" are compiled for speed (-O2), all others for size: one more line at the top of their SCsub."""
    done = []
    for part in (profiles["common"], profiles[name]):
        for folder in part.get("fast", {}):
            file = copy / folder / "SCsub"
            text = re.sub(r"(?m)^.*  # added by tools/engine\n", "", file.read_text(encoding="utf-8")) if file.is_file() else ""
            use = "env_modules" if 'Import("env_modules")\n' in text else "env"
            head = 'Import("%s")\n' % use
            if head not in text:
                print("note: %s has no SCsub as expected; it is compiled for size" % folder)
                continue
            if not off:
                text = text.replace(head, head + '%s = %s.Clone(CCFLAGS=%s["CCFLAGS"] + ["-O2"])  # added by tools/engine\n' % (use, use, use), 1)
                done.append(folder)
            file.write_text(text, encoding="utf-8")
    return done


def pack(engine_zip, target):
    """Packs again with the strongest deflate and one fixed date: the same files give the same zip."""
    target.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(engine_zip) as old, zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as new:
        for name in sorted(old.namelist()):
            info = zipfile.ZipInfo(name, (2026, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o644 << 16
            new.writestr(info, old.read(name))


def facts(target, more):
    """What stands in the json beside a zip. The sizes are read from the zip itself."""
    with zipfile.ZipFile(target) as z:
        wasm = z.read("godot.wasm")
    body = target.read_bytes()
    out = dict(more)
    out["zip"] = {"file": target.name, "bytes": len(body), "sha256": hashlib.sha256(body).hexdigest()}
    out["wasm"] = {"bytes": len(wasm), "gzip": len(gzip.compress(wasm, 9, mtime=0))}
    return out


def check_room(work):
    free = shutil.disk_usage(work if work.exists() else work.parent).free / 1e9
    if free < NEEDS_GB["disk"]:
        raise Stop("only %.1f GB free beside %s; a build needs %d GB" % (free, work, NEEDS_GB["disk"]))


def build(args):
    source = Path(args.source).resolve()
    if not (source / "SConstruct").is_file() or not (source / "platform" / "web").is_dir():
        raise Stop("%s is no engine source. git clone --branch 4.7.2-stable --depth 1 https://github.com/godotengine/godot" % source)
    number, status = engine_version(source)
    work = Path(args.work).resolve()
    copy, profile_file = work / ("engine-" + args.name), work / ("web_%s.gdbuild" % args.name)
    scons, emcc, missing = find_tools(args.scons, args.emsdk)
    profiles = load_profiles()
    line = command(args.name, profile_file, [scons or "scons"], args.jobs, args.optimize, args.lto, profiles, args.link_map)
    if args.dry_run:
        print("engine  %s %s, %s" % (number, status, source))
        print("in      %s" % copy)
        print("run     %s" % " ".join('"%s"' % x if " " in x else x for x in line))
        for text in missing:
            print("missing " + text)
        return 0
    if missing:
        raise Stop("\n".join(missing))
    env = environment(emcc, args.jobs)
    has, want = compiler_version(emcc, env), EMSCRIPTEN.get(number)
    if want and has != want:
        raise Stop("Emscripten is %s, the official template of %s is made with %s. Take that one." % (has, number, want))
    check_room(work)
    work.mkdir(parents=True, exist_ok=True)
    print("copied" if copy_source(source, copy) else "the copy of last time is used", copy, flush=True)
    edited = edit(profiles, args.name, copy)
    fast = quicken(profiles, args.name, copy, args.optimize == "speed" or args.no_fast)
    _, classes = merged(profiles, args.name)
    profile_file.write_text(json.dumps({"type": "build_profile", "disabled_build_options": {}, "disabled_classes": classes}, indent=1))
    shutil.rmtree(copy / "bin" / ".web_zip", ignore_errors=True)
    for old in (copy / "bin").glob("*.zip"):
        old.unlink()
    code = subprocess.run(["nice", "-n", "19", *line], cwd=copy, env=env).returncode
    made = sorted((copy / "bin").glob("godot.web.template_release.*.zip"))
    if code != 0 or len(made) != 1:
        raise Stop("the build failed (scons said %d); the reason stands above" % code)
    target = Path(args.out).resolve() / ("web_%s.zip" % args.name)
    pack(made[0], target)
    more = {"template": args.name, "engine": "%s.%s" % (number, status), "commit": commit_of(source), "emscripten": has,
            "switches": [x for x in line[1:] if not x.startswith(("-j", "build_profile=", "linkflags="))], "edited": edited, "fast": fast, "classes_off": classes, "words": also_gone(profiles, args.name)}
    data = facts(target, more)
    target.with_suffix(".json").write_text(json.dumps(data, indent=1) + "\n", encoding="utf-8")
    print("%s  %.2f MB, wasm %.2f MB, sent with gzip %.2f MB" % (
        target, data["zip"]["bytes"] / 1e6, data["wasm"]["bytes"] / 1e6, data["wasm"]["gzip"] / 1e6))
    if not args.keep:
        shutil.rmtree(copy)
    print("next: node tools/engine/measure.cjs %s --full <official web_nothreads_release.zip> --write" % target)
    return 0


def check(args):
    scons, emcc, missing = find_tools(args.scons, args.emsdk)
    for text in missing:
        print("missing " + text)
    if not missing:
        print("scons      " + scons)
        print("Emscripten %s in %s" % (compiler_version(emcc, environment(emcc, 1)), emcc))
        print("next: build 2d --source <engine folder> --work <folder with %d GB free>" % NEEDS_GB["disk"])
    return 1 if missing else 0


def main(argv=None):
    top = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = top.add_subparsers(dest="what", required=True)
    for what in ("check", "build"):
        p = sub.add_parser(what)
        p.add_argument("--scons", default="", help="the program scons, when it is not in the PATH")
        p.add_argument("--emsdk", default="", help="the folder emsdk, when emcc is not in the PATH")
        if what == "check":
            continue
        p.add_argument("name", choices=NAMES)
        p.add_argument("--source", required=True, help="any folder with the engine's source; it is copied, never changed")
        p.add_argument("--work", required=True, help="where the copy and the objects go")
        p.add_argument("--out", default=str(OUT))
        p.add_argument("--jobs", type=int, default=2, help="programs at once; each takes about 1 GB")
        p.add_argument("--optimize", default="size", choices=("size", "size_extra", "speed"))
        p.add_argument("--lto", default="thin", choices=("none", "thin", "full"))
        p.add_argument("--no-fast", action="store_true", help="also the folders under \"fast\" in profiles.json for size")
        p.add_argument("--link-map", default="", help="also write how large each function became, to this file")
        p.add_argument("--keep", action="store_true", help="keep copy and objects: the next run compiles only changes")
        p.add_argument("--dry-run", action="store_true")
    args = top.parse_args(argv)
    try:
        return {"check": check, "build": build}[args.what](args)
    except Stop as stop:
        print("stop: %s" % stop, file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
