"""Tests for studio scripts. Run: python3 -m unittest discover -s scripts/tests"""

from __future__ import annotations

import contextlib
import io
import sys
import tempfile
import unittest
from collections import Counter
from pathlib import Path

SCRIPTS = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(SCRIPTS))

import gate_status  # noqa: E402
import new_app  # noqa: E402
import similarity_check as sim  # noqa: E402
import validate_repo  # noqa: E402

CONCEPT = """# Concept brief: Tide Timer

- **Slug:** `tide-timer`  ·  **Kind:** app

## One-line pitch
A pomodoro focus timer where each work session fills an ocean tide animation.

## The gap
Existing focus timers are sterile; users want calm visual progress.

## Competitors (top 5)
| App | Installs band |

## Differentiator
Tide visual progress, ambient wave sounds generated procedurally, weekly tide chart.

## Score
| Demand |
"""


def quiet(fn, *a, **kw):
    with contextlib.redirect_stdout(io.StringIO()):
        return fn(*a, **kw)


class SimilarityTests(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        self.concept = self.tmp / "concept.md"
        self.concept.write_text(CONCEPT)

    def test_parse_concept_keeps_only_distinctive_sections(self):
        slug, name, text = sim.parse_concept(self.concept)
        self.assertEqual((slug, name), ("tide-timer", "Tide Timer"))
        self.assertIn("ocean", text)
        self.assertNotIn("Installs", text)

    def test_cosine_bounds(self):
        a = sim.features("ocean tide focus timer")
        self.assertAlmostEqual(sim.cosine(a, a), 1.0)
        self.assertEqual(sim.cosine(a, Counter()), 0.0)

    def test_near_copy_of_own_app_blocks(self):
        registry = [{
            "slug": "wave-focus", "name": "Wave Focus", "status": "live",
            "pitch": "A pomodoro focus timer where each work session fills an ocean tide animation.",
            "keywords": "focus timer tide ocean pomodoro",
            "differentiator": "Tide visual progress, ambient wave sounds, weekly tide chart.",
        }]
        slug, name, text = sim.parse_concept(self.concept)
        r = sim.compare(slug, name, text, registry, [])
        self.assertEqual(r["verdict"], "BLOCK")

    def test_unrelated_app_passes(self):
        registry = [{
            "slug": "pixel-garden", "name": "Pixel Garden", "status": "live",
            "pitch": "Grow tiny pixel plants by solving colour-matching puzzles.",
            "keywords": "puzzle garden pixel colour", "differentiator": "plant collection",
        }]
        slug, name, text = sim.parse_concept(self.concept)
        r = sim.compare(slug, name, text, registry, [])
        self.assertEqual(r["verdict"], "PASS")

    def test_self_and_rejected_rows_ignored(self):
        registry = [
            {"slug": "tide-timer", "name": "Tide Timer", "status": "proposed",
             "pitch": CONCEPT, "keywords": "", "differentiator": ""},
            {"slug": "old", "name": "Tide Timer Pro", "status": "rejected",
             "pitch": CONCEPT, "keywords": "", "differentiator": ""},
        ]
        slug, name, text = sim.parse_concept(self.concept)
        self.assertEqual(sim.compare(slug, name, text, registry, [])["verdict"], "PASS")

    def test_store_name_clash_blocks(self):
        slug, name, text = sim.parse_concept(self.concept)
        r = sim.compare(slug, name, text, [], [{"name": "Tide Timer!", "summary": "x", "keywords": ""}])
        self.assertEqual(r["verdict"], "BLOCK")


class GateStatusTests(unittest.TestCase):
    def setUp(self):
        self.apps = Path(tempfile.mkdtemp())
        (self.apps / "demo" / "gates").mkdir(parents=True)

    def write_gate(self, gate, verdict, app="demo"):
        (self.apps / "demo" / "gates" / f"{gate}.md").write_text(
            f"---\ngate: {gate}\napp: {app}\nverdict: {verdict}\nreviewer: x\n---\n# body\n"
        )

    def run_status(self, *extra):
        return quiet(gate_status.main, ["demo", "--apps-dir", str(self.apps), *extra])

    def test_all_pass_ships(self):
        for g in gate_status.SHIP_GATES:
            self.write_gate(g, "PASS")
        self.assertEqual(self.run_status(), 0)

    def test_one_block_is_no_ship(self):
        for g in gate_status.SHIP_GATES:
            self.write_gate(g, "PASS")
        self.write_gate("uniqueness", "BLOCK")
        self.assertEqual(self.run_status(), 1)

    def test_missing_gate_is_no_ship(self):
        for g in ("qa", "compliance", "legal"):
            self.write_gate(g, "PASS")
        self.assertEqual(self.run_status(), 1)

    def test_wrong_app_field_is_invalid(self):
        for g in gate_status.SHIP_GATES:
            self.write_gate(g, "PASS", app="other")
        self.assertEqual(self.run_status(), 1)

    def test_precheck(self):
        self.write_gate("uniqueness-precheck", "PASS")
        self.assertEqual(self.run_status("--precheck"), 0)

    def test_compliance_prebuild_is_not_the_compliance_gate(self):
        for g in ("qa", "uniqueness", "legal", "compliance-prebuild"):
            self.write_gate(g, "PASS")
        self.assertEqual(self.run_status(), 1)
        self.assertNotIn("compliance-prebuild", gate_status.SHIP_GATES)
        self.assertNotIn("compliance-prebuild", gate_status.PRECHECK_GATES)

    def test_compliance_prebuild_is_a_valid_gate_file_name(self):
        self.assertIn("compliance-prebuild", validate_repo.GATE_FILES)
        self.assertNotIn("compliance-prebuild", validate_repo.SHIP_GATE_FILES)


class NewAppTests(unittest.TestCase):
    def test_copy_renames_package_and_fixes_core_path(self):
        for kind in ("app", "game"):
            out = Path(tempfile.mkdtemp()) / "nested" / "app"
            quiet(new_app.main, ["tide-timer", "--name", "Tide Timer", "--kind", kind,
                                 "--out", str(out), "--skip-flutter"])
            pubspec = (out / "pubspec.yaml").read_text()
            self.assertIn("name: tide_timer", pubspec)
            core_line = [l for l in pubspec.splitlines() if "path:" in l][0]
            core = (out / core_line.split("path:")[1].strip()).resolve()
            self.assertEqual(core, new_app.CORE.resolve())
            config = (out / "lib" / "app" / "app_config.dart").read_text()
            self.assertIn("appName = 'Tide Timer'", config)
            for dart in out.rglob("*.dart"):
                self.assertNotIn(f"package:{new_app.STARTER_PACKAGES[kind]}/", dart.read_text())

    def test_bad_slug_rejected(self):
        with self.assertRaises(SystemExit), contextlib.redirect_stderr(io.StringIO()):
            new_app.main(["Bad Slug", "--name", "x", "--kind", "app", "--skip-flutter",
                          "--out", tempfile.mkdtemp()])

    def test_patch_android_injects_admob_placeholder(self):
        out = Path(tempfile.mkdtemp())
        main_dir = out / "android" / "app" / "src" / "main"
        main_dir.mkdir(parents=True)
        (main_dir / "AndroidManifest.xml").write_text(
            '<manifest>\n    <application\n        android:label="x"\n        android:icon="@mipmap/ic_launcher">\n'
            "        <activity/>\n    </application>\n</manifest>\n"
        )
        (out / "android" / "app" / "build.gradle.kts").write_text(
            "android {\n    defaultConfig {\n        applicationId = \"a\"\n    }\n}\n"
        )
        new_app.patch_android(out, "Tide Timer")
        manifest = (main_dir / "AndroidManifest.xml").read_text()
        self.assertIn('android:label="Tide Timer"', manifest)
        self.assertIn("com.google.android.gms.ads.APPLICATION_ID", manifest)
        self.assertIn("${admobAppId}", manifest)
        gradle = (out / "android" / "app" / "build.gradle.kts").read_text()
        self.assertIn(new_app.TEST_ADMOB_APP_ID, gradle)
        new_app.patch_android(out, "Tide Timer")  # idempotent
        self.assertEqual(gradle.count("admobAppId"),
                         (out / "android" / "app" / "build.gradle.kts").read_text().count("admobAppId"))
        self.assertEqual(gradle.count(new_app.LINT_MARKER), 1)
        self.assertEqual((out / "android" / "app" / "build.gradle.kts").read_text().count("checkReleaseBuilds"), 1)

    def test_lint_workaround_inside_android_block(self):
        kts = "plugins {\n}\n\nandroid {\n    namespace = \"a\"\n}\n"
        out = new_app.add_lint_workaround(kts, kts=True)
        self.assertIn("android {\n    // " + new_app.LINT_MARKER, out)
        self.assertIn("checkReleaseBuilds = false", out)
        self.assertEqual(new_app.add_lint_workaround(out, kts=True), out)
        groovy = new_app.add_lint_workaround("android {\n    namespace 'a'\n}\n", kts=False)
        self.assertIn("checkReleaseBuilds false", groovy)

    def test_existing_apps_have_lint_workaround(self):
        # Only ad-supported apps pull webview_flutter_android (via google_mobile_ads).
        for gradle in (new_app.ROOT / "apps").glob("*/app/android/app/build.gradle*"):
            pubspec = gradle.parents[2] / "pubspec.yaml"
            if "studio_core:" not in pubspec.read_text():
                continue
            with self.subTest(app=gradle.parts[-5]):
                self.assertIn(new_app.LINT_MARKER, gradle.read_text())

    def test_no_ads_copy_uses_studio_base(self):
        out = Path(tempfile.mkdtemp()) / "nested" / "app"
        quiet(new_app.main, ["tide-ledger", "--name", "Tide Ledger", "--kind", "app",
                             "--no-ads", "--out", str(out), "--skip-flutter"])
        pubspec = (out / "pubspec.yaml").read_text()
        self.assertIn("name: tide_ledger", pubspec)
        self.assertNotIn("studio_core:", pubspec)
        self.assertNotIn("\n  google_mobile_ads:", pubspec)
        base_line = [l for l in pubspec.splitlines() if "path:" in l][0]
        base = (out / base_line.split("path:")[1].strip()).resolve()
        self.assertEqual(base, new_app.BASE.resolve())
        self.assertIn("appName = 'Tide Ledger'",
                      (out / "lib" / "app" / "app_config.dart").read_text())
        for dart in out.rglob("*.dart"):
            text = dart.read_text()
            self.assertNotIn(f"package:{new_app.NOADS_PACKAGE}/", text)
            self.assertNotIn("package:studio_core/", text)

    def test_no_ads_rejected_for_games(self):
        with self.assertRaises(SystemExit), contextlib.redirect_stderr(io.StringIO()):
            new_app.main(["tide-game", "--name", "x", "--kind", "game", "--no-ads",
                          "--skip-flutter", "--out", tempfile.mkdtemp()])

    def test_patch_android_no_ads_removes_network_permissions(self):
        out = Path(tempfile.mkdtemp())
        main_dir = out / "android" / "app" / "src" / "main"
        main_dir.mkdir(parents=True)
        (main_dir / "AndroidManifest.xml").write_text(
            '<manifest xmlns:android="http://schemas.android.com/apk/res/android">\n'
            '    <application\n        android:label="x">\n'
            "        <activity/>\n    </application>\n</manifest>\n"
        )
        gradle_text = "android {\n    defaultConfig {\n        applicationId = \"a\"\n    }\n}\n"
        (out / "android" / "app" / "build.gradle.kts").write_text(gradle_text)
        new_app.patch_android(out, "Tide Ledger", no_ads=True)
        new_app.patch_android(out, "Tide Ledger", no_ads=True)  # idempotent
        manifest = (main_dir / "AndroidManifest.xml").read_text()
        self.assertIn('android:label="Tide Ledger"', manifest)
        self.assertNotIn("APPLICATION_ID", manifest)
        self.assertEqual(manifest.count('xmlns:tools="http://schemas.android.com/tools"'), 1)
        for perm in new_app.NOADS_REMOVED_PERMISSIONS:
            self.assertEqual(
                manifest.count(f'<uses-permission android:name="{perm}" tools:node="remove"/>'), 1)
        self.assertEqual((out / "android" / "app" / "build.gradle.kts").read_text(), gradle_text)


class ValidateRepoTests(unittest.TestCase):
    def test_current_repo_is_valid(self):
        validate_repo.errors.clear()
        self.assertEqual(quiet(validate_repo.main), 0, validate_repo.errors)

    def test_real_admob_id_is_detected(self):
        real = "ca-app-pub-" + "1234567890123456/1234567890"  # split so the validator does not flag this file
        test = "ca-app-pub-3940256099942544/6300978111"
        found = [m.group(1) for m in validate_repo.ADMOB_ID.finditer(f"{real} {test}")]
        self.assertEqual([f for f in found if f != validate_repo.TEST_PUBLISHER], ["1234567890123456"])

    def test_forbidden_files(self):
        for name in ("android/app/google-services.json", "upload.jks", "android/key.properties",
                     "release.keystore", "apps/host-folio/app/test/backup.hfkey", "certs/key.pem",
                     "upload.p12", "UPLOAD.JKS", "Key.PEM"):
            self.assertTrue(validate_repo.FORBIDDEN_NAMES.search(name), name)
        for name in ("lib/main.dart", "lib/hfkey_codec.dart", "docs/pem-notes.md", "a.pem.md"):
            self.assertFalse(validate_repo.FORBIDDEN_NAMES.search(name), name)


if __name__ == "__main__":
    unittest.main()
