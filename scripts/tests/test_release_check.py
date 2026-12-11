"""Tests for scripts/release_check.py. Run: python3 -m unittest discover -s scripts/tests"""

from __future__ import annotations

import contextlib
import io
import os
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

SCRIPTS = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(SCRIPTS))

import release_check as rc  # noqa: E402

# Built at runtime so validate_repo.py's committed-real-ID scan never matches.
PUB = "1" * 16
REAL_APP_ID = "ca-app-pub-" + PUB + "~" + "2" * 10
REAL_BANNER = "ca-app-pub-" + PUB + "/" + "3" * 10
REAL_INTERSTITIAL = "ca-app-pub-" + PUB + "/" + "4" * 10
REAL_REWARDED = "ca-app-pub-" + PUB + "/" + "5" * 10
TEST_APP_ID = "ca-app-pub-3940256099942544~3347511713"
TEST_BANNER = "ca-app-pub-3940256099942544/6300978111"

DEBUG_SIGNED = """
android {
    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}
"""
UPLOAD_SIGNED = """
android {
    signingConfigs {
        create("upload") {
            storeFile = System.getenv("UPLOAD_KEYSTORE_PATH")?.let { file(it) }
        }
    }
    buildTypes {
        release {
            // signingConfig = signingConfigs.getByName("debug")
            signingConfig = signingConfigs.getByName("upload")
        }
    }
}
"""
GROOVY_DEBUG = """
android {
    buildTypes {
        release {
            signingConfig signingConfigs.debug
        }
    }
}
"""


def good_env() -> dict[str, str]:
    return {
        "PRIVACY_POLICY_URL": "https://studio.github.io/shaping-steps/privacy",
        "ADMOB_APP_ID": REAL_APP_ID,
        "ADMOB_BANNER_ID": REAL_BANNER,
        "ADMOB_INTERSTITIAL_ID": REAL_INTERSTITIAL,
    }


class ReleaseCheckTests(unittest.TestCase):
    def setUp(self):
        self.app = Path(tempfile.mkdtemp())
        (self.app / "android" / "app").mkdir(parents=True)
        self.gradle = self.app / "android" / "app" / "build.gradle.kts"
        self.gradle.write_text(UPLOAD_SIGNED)

    def run_all(self, env, units=("banner", "interstitial")):
        return rc.run_checks(self.app, env, list(units))

    def test_all_real_values_pass(self):
        self.assertEqual(self.run_all(good_env()), [])

    def test_privacy_url_unset_or_placeholder_fails(self):
        for bad in [None, "", "  ", "https://example.com/privacy", "https://www.example.org/p",
                    "http://studio.github.io/privacy", "https://{{HOST}}/privacy", "not a url"]:
            with self.subTest(bad=bad):
                self.assertTrue(rc.check_privacy_url(bad))
        self.assertEqual(rc.check_privacy_url("https://studio.github.io/privacy"), [])

    def test_test_app_id_fails(self):
        env = good_env() | {"ADMOB_APP_ID": TEST_APP_ID}
        errors = self.run_all(env)
        self.assertEqual(len(errors), 1)
        self.assertIn("test App ID", errors[0])

    def test_missing_or_malformed_app_id_fails(self):
        for bad in [None, "", REAL_BANNER, "ca-app-pub-123~456"]:
            with self.subTest(bad=bad):
                self.assertTrue(rc.check_app_id(bad))

    def test_test_unit_id_fails(self):
        env = good_env() | {"ADMOB_BANNER_ID": TEST_BANNER}
        self.assertTrue(any("ADMOB_BANNER_ID" in e for e in self.run_all(env)))

    def test_missing_unit_id_fails(self):
        env = good_env()
        del env["ADMOB_INTERSTITIAL_ID"]
        self.assertTrue(any("ADMOB_INTERSTITIAL_ID is not set" in e for e in self.run_all(env)))

    def test_rewarded_required_only_when_listed(self):
        self.assertEqual(self.run_all(good_env()), [])
        errors = self.run_all(good_env(), units=("banner", "interstitial", "rewarded"))
        self.assertTrue(any("ADMOB_REWARDED_ID" in e for e in errors))
        env = good_env() | {"ADMOB_REWARDED_ID": REAL_REWARDED}
        self.assertEqual(self.run_all(env, units=("banner", "interstitial", "rewarded")), [])

    def test_optional_unit_that_is_set_must_be_real(self):
        env = good_env() | {"ADMOB_REWARDED_ID": "ca-app-pub-3940256099942544/5224354917"}
        self.assertTrue(any("ADMOB_REWARDED_ID" in e for e in self.run_all(env)))

    def test_debug_signed_release_fails(self):
        for text in [DEBUG_SIGNED, GROOVY_DEBUG]:
            with self.subTest(text=text):
                self.gradle.write_text(text)
                errors = rc.check_signing(self.app)
                self.assertTrue(any("debug key" in e for e in errors))

    def test_commented_out_debug_line_is_ignored(self):
        self.assertEqual(rc.check_signing(self.app), [])

    def test_release_without_signing_config_fails(self):
        self.gradle.write_text('android { buildTypes { release { isMinifyEnabled = false } } }')
        self.assertTrue(any("no signingConfig" in e for e in rc.check_signing(self.app)))

    def test_missing_gradle_file_fails(self):
        self.gradle.unlink()
        self.assertTrue(rc.check_signing(self.app))

    def test_keystore_in_app_tree_fails(self):
        (self.app / "android" / "app" / "upload.jks").write_bytes(b"x")
        self.assertTrue(any("keystore" in e for e in rc.check_signing(self.app)))

    def test_main_exit_codes_and_no_secret_echo(self):
        out = io.StringIO()
        with mock.patch.dict(os.environ, good_env(), clear=True), contextlib.redirect_stdout(out):
            self.assertEqual(rc.main(["--app-dir", str(self.app)]), 0)
        self.gradle.write_text(DEBUG_SIGNED)
        env = good_env() | {"ADMOB_BANNER_ID": TEST_BANNER}
        out = io.StringIO()
        with mock.patch.dict(os.environ, env, clear=True), contextlib.redirect_stdout(out):
            self.assertEqual(rc.main(["--app-dir", str(self.app)]), 1)
        self.assertNotIn(REAL_APP_ID, out.getvalue())
        self.assertNotIn(REAL_INTERSTITIAL, out.getvalue())

    def test_ads_free_app_passes_without_admob(self):
        (self.app / "pubspec.lock").write_text("packages:\n  studio_base:\n    dependency: direct main\n")
        env = {"PRIVACY_POLICY_URL": good_env()["PRIVACY_POLICY_URL"]}
        self.assertEqual(self.run_all(env, units=("none",)), [])

    def test_ads_free_app_with_ads_sdk_or_ids_fails(self):
        (self.app / "pubspec.lock").write_text(
            "packages:\n  google_mobile_ads:\n    dependency: transitive\n")
        env = {"PRIVACY_POLICY_URL": good_env()["PRIVACY_POLICY_URL"], "ADMOB_APP_ID": REAL_APP_ID}
        errors = self.run_all(env, units=("none",))
        self.assertTrue(any("google_mobile_ads" in e for e in errors))
        self.assertTrue(any("ADMOB_APP_ID is set" in e for e in errors))
        self.assertFalse(any(REAL_APP_ID in e for e in errors))

    def test_ads_free_app_without_lock_fails(self):
        env = {"PRIVACY_POLICY_URL": good_env()["PRIVACY_POLICY_URL"]}
        self.assertTrue(any("pubspec.lock" in e for e in self.run_all(env, units=("none",))))

    def test_current_pilot_app_is_blocked_today(self):
        """The guard is expected to fail on shaping-steps until RP-1/3/4 are done."""
        app = rc.ROOT / "apps" / "shaping-steps" / "app"
        if not app.is_dir():
            self.skipTest("shaping-steps not present")
        with mock.patch.dict(os.environ, {}, clear=True), contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(rc.main(["shaping-steps"]), 1)


if __name__ == "__main__":
    unittest.main()
