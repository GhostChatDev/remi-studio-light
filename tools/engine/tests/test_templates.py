"""The two zips that lie in tools/web: the json beside each fits it, it was made with the profile that stands here, and it is small."""
import json
import sys
import unittest
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import build_web as bw

WEB = HERE.parent.parent / "web"


class Templates(unittest.TestCase):
    def test_the_json_fits_the_zip_and_the_zip_is_small(self):
        for name in bw.NAMES:
            file = WEB / ("web_%s.zip" % name)
            about = json.loads(file.with_suffix(".json").read_text(encoding="utf-8"))
            real = bw.facts(file, {})
            self.assertEqual({k: about[k] for k in real}, real, "build it again, do not edit it")
            self.assertLess(about["zip"]["bytes"], 10_000_000, name)
            with zipfile.ZipFile(file) as z:
                self.assertEqual(sorted(z.namelist()), ["godot.audio.position.worklet.js", "godot.audio.worklet.js", "godot.html",
                                                        "godot.js", "godot.offline.html", "godot.service.worker.js", "godot.wasm"])

    def test_it_was_made_with_this_profile(self):
        profiles = bw.load_profiles()
        for name in bw.NAMES:
            about = json.loads((WEB / ("web_%s.json" % name)).read_text(encoding="utf-8"))
            switches, classes = bw.merged(profiles, name)
            self.assertEqual(about["classes_off"], classes, "profiles.json changed: build %s again" % name)
            self.assertEqual([s for s in ("%s=%s" % p for p in switches.items()) if s not in about["switches"]], [])
            self.assertEqual("Node3D" in about["gone"], name == "2d")
            self.assertRegex(about["commit"], r"^[0-9a-f]{40}$")

    def test_the_papers_of_the_engine_lie_beside_it(self):
        self.assertIn("Copyright (c) 2014-present Godot Engine contributors", (WEB / "LICENSE.txt").read_text(encoding="utf-8"))
        self.assertIn("Files: thirdparty/freetype/*", (WEB / "COPYRIGHT.txt").read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
