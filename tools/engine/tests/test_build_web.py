"""The builder of our web templates, without compiling: what it would run, and that the profiles name things the engine has and leave
in peace what our games use.   python3 -m unittest discover tools/engine/tests"""
import contextlib
import io
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent.parent
sys.path.insert(0, str(HERE.parent))
import build_web as bw

LIST = """extends SceneTree
func _init() -> void:
	for c in ClassDB.get_class_list():
		print("CLASS %s %s" % [c, ClassDB.get_parent_class(c)])
	quit()
"""


def engine_classes():
    """class -> parent, asked from the Godot program itself; None without one."""
    if not shutil.which("godot"):
        return None
    with tempfile.TemporaryDirectory() as box:
        script = Path(box) / "list.gd"
        script.write_text(LIST)
        said = subprocess.run(["godot", "--headless", "--path", box, "-s", str(script)], capture_output=True, text=True).stdout
    return {m[0]: m[1] for m in re.findall(r"^CLASS (\w+) ?(\w*)$", said, re.M)}


def run(*argv):
    out, err = io.StringIO(), io.StringIO()
    with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
        code = bw.main(list(argv))
    return code, out.getvalue() + err.getvalue()


def toy_source(folder, number=("4", "7", "2")):
    (folder / "platform" / "web").mkdir(parents=True)
    (folder / "SConstruct").write_text("")
    (folder / "version.py").write_text('major = %s\nminor = %s\npatch = %s\nstatus = "stable"\n' % number)
    return folder


class Profiles(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.profiles = bw.load_profiles()
        cls.classes = engine_classes()

    def test_every_line_has_its_reason(self):
        for name in ("common", *bw.NAMES):
            part = self.profiles[name]
            for key, (value, why) in part["switches"].items():
                self.assertIn(value, ("yes", "no"), key)
                self.assertGreater(len(why), 15, key)
            for folder, why in part.get("fast", {}).items():
                self.assertGreater(len(why), 15, folder)
            for module, said in part["modules_off"].items():
                self.assertGreater(len(said if isinstance(said, str) else said[0]), 15, module)
            for group in part["classes_off"]:
                self.assertGreater(len(group["why"]), 15)

    def test_every_name_is_a_class_of_the_engine(self):
        if self.classes is None:
            self.skipTest("no godot in the PATH")
        self.assertGreater(len(self.classes), 900)
        for name in bw.NAMES:
            strange = [c for c in bw.merged(self.profiles, name)[1] if c not in self.classes]
            self.assertEqual(strange, [], name)

    def test_no_class_goes_that_is_the_parent_of_one_that_we_use(self):
        """The engine drops all children of a class that is dropped. Tools of the editor and tests never run in a browser."""
        if self.classes is None:
            self.skipTest("no godot in the PATH")
        used = {}
        word = re.compile(r"\b[A-Z]\w+\b")
        for folder in ("proof", "starters", "shelf"):
            for file in (ROOT / folder).rglob("*"):
                if file.suffix not in (".gd", ".tscn", ".tres", ".godot") or {"tests", "tools", ".godot"} & set(file.parts):
                    continue
                text = file.read_text(encoding="utf-8", errors="replace")
                if file.suffix == ".gd":
                    text = re.sub(r"(?m)#.*$", "", text)
                found = {w for w in word.findall(text) if w in self.classes}
                if any(w.startswith("Editor") for w in found) or {"components", "views"} & set(file.parts[-3:]):
                    continue                                                            # a panel of the editor
                for w in found:
                    used.setdefault(w, str(file.relative_to(ROOT)))
        self.assertGreater(len(used), 150)
        off = set(bw.merged(self.profiles, "3d")[1])
        for name, file in used.items():
            line, at = [], name
            while at:
                line.append(at)
                at = self.classes.get(at, "")
            self.assertEqual(off & set(line), set(), "%s in %s" % (name, file))

    def test_no_class_goes_in_silence_with_its_parent(self):
        if self.classes is None:
            self.skipTest("no godot in the PATH")
        off = set(bw.merged(self.profiles, "3d")[1])
        self.assertEqual([c for c, parent in self.classes.items() if parent in off and c not in off], [], "write them down too")

    def test_2d_loses_3d_and_3d_keeps_it(self):
        self.assertEqual(bw.merged(self.profiles, "2d")[0].get("disable_3d"), "yes")
        self.assertNotIn("disable_3d", bw.merged(self.profiles, "3d")[0])


class Builder(unittest.TestCase):
    def setUp(self):
        self.box = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.box)

    def test_dry_run_prints_the_exact_command_and_touches_nothing(self):
        source, work = toy_source(self.box / "engine"), self.box / "work"
        code, said = run("build", "2d", "--source", str(source), "--work", str(work), "--jobs", "3", "--dry-run")
        self.assertEqual(code, 0)
        line = next(x for x in said.splitlines() if x.startswith("run"))
        want = bw.command("2d", work / "web_2d.gdbuild", [shutil.which("scons") or "scons"], 3)
        self.assertEqual(line.split()[1:], " ".join(want).split())
        for part in ("-j3", "platform=web", "target=template_release", "threads=no", "production=yes", "disable_3d=yes",
                     "wasm_simd=yes", "module_theora_enabled=no", "build_profile=" + str(work / "web_2d.gdbuild")):
            self.assertIn(part, line.split())
        self.assertFalse(work.exists())

    def test_any_engine_folder_and_a_wrong_one_is_refused(self):
        source = toy_source(self.box / "newer", ("4", "9", "0"))
        self.assertIn("4.9 stable", run("build", "3d", "--source", str(source), "--work", str(self.box / "w"), "--dry-run")[1])
        code, said = run("build", "3d", "--source", str(self.box), "--work", str(self.box / "w"))
        self.assertEqual(code, 2)
        self.assertIn("is no engine source", said)

    def test_a_change_of_the_source_is_made_once_and_a_line_that_is_gone_is_said(self):
        one = {"why": "a reason", "file": "a.cpp", "old": "return 1;", "new": "return 0;"}
        profiles = {"common": {"edits": [one, dict(one, old="gone", new="never")]}, "2d": {}}
        (self.box / "a.cpp").write_text("int a() { return 1; }")
        for _ in range(2):
            with contextlib.redirect_stdout(io.StringIO()) as said:
                self.assertEqual(bw.edit(profiles, "2d", self.box), ["a.cpp"])
            self.assertIn('no line "gone"', said.getvalue())
        self.assertEqual((self.box / "a.cpp").read_text(), "int a() { return 0;  // changed by tools/engine }")

    def test_folders_for_speed_get_one_line_and_lose_it_again(self):
        file = self.box / "modules" / "a" / "SCsub"
        file.parent.mkdir(parents=True)
        file.write_text('Import("env")\nImport("env_modules")\nenv_a = env_modules.Clone()\n')
        profiles = {"common": {"fast": {"modules/a": "a reason"}}, "2d": {}}
        before = file.read_text()
        for _ in range(2):
            self.assertEqual(bw.quicken(profiles, "2d", self.box), ["modules/a"])
        self.assertEqual(file.read_text().count("-O2"), 1)
        self.assertLess(file.read_text().index("-O2"), file.read_text().index("env_a"))
        bw.quicken(profiles, "2d", self.box, True)
        self.assertEqual(file.read_text(), before)

    def test_missing_tools_are_named_with_the_way_to_get_them(self):
        _, _, missing = bw.find_tools("", str(self.box))
        self.assertTrue(any("emsdk install" in m for m in missing))

    def test_same_files_same_zip_and_the_facts_fit(self):
        engine_zip = self.box / "a.zip"
        with zipfile.ZipFile(engine_zip, "w") as z:
            z.writestr("godot.wasm", b"wasm" * 999)
            z.writestr("godot.js", "x")
        bw.pack(engine_zip, self.box / "one.zip")
        bw.pack(engine_zip, self.box / "two.zip")
        self.assertEqual((self.box / "one.zip").read_bytes(), (self.box / "two.zip").read_bytes())
        self.assertEqual(bw.facts(self.box / "one.zip", {"template": "2d"})["wasm"]["bytes"], 3996)


if __name__ == "__main__":
    unittest.main()
