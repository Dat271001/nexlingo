from pathlib import Path
import unittest
from unittest.mock import Mock, patch

from impact import select
from play_release import choose, upload_bundle


class ImpactTests(unittest.TestCase):
    def decision(self, changed, branch=True, files=None):
        files = files or []
        with patch("impact.git", side_effect=[changed.encode(), "\0".join(files).encode()]), \
             patch.object(Path, "is_file", return_value=True), \
             patch.object(Path, "read_text", side_effect=[
                 "import 'package:nexlingo/features/a/data.dart';" if "/b/" in p else ""
                 for p in files]):
            return select("a" * 40, branch)

    def test_docs(self):
        self.assertEqual(self.decision("docs/setup.md")[0], "docs")
        self.assertEqual(self.decision("docs/setup.md", False)[0], "full")

    def test_uncertain(self):
        for p in ["lib/core/cache.dart", "pubspec.lock", ".github/workflows/ci.yml",
                  "lib/features/a/data.g.dart", "lib/features/no_tests/a.dart"]:
            self.assertEqual(self.decision(p)[0], "full")

    def test_consumers_and_own_feature(self):
        files = ["lib/features/a/data.dart", "lib/features/b/logic.dart",
                 "test/features/a/unit_test.dart", "test/features/b/widget_test.dart",
                 "test/features/c/other_test.dart"]
        self.assertEqual(self.decision(files[0], files=files), ("affected", files[2:4]))


def track(name, marker, code, status="completed"):
    return {"track": name, "releases": [{"name": marker, "versionCodes": [str(code)],
                                         "status": status}]}


class ReleaseTests(unittest.TestCase):
    def test_reuse_exact_candidate(self):
        tracks = [track("internal", "abc", 18), track("production", "old", 17)]
        self.assertEqual(choose(tracks, "abc", 0), ("done", 0))
        self.assertEqual(choose(tracks, "changed", 0), ("build", 19))

    def test_no_downgrade(self):
        tracks = [track("internal", "abc", 17), track("production", "old", 20)]
        self.assertEqual(choose(tracks, "new", 0), ("build", 21))

    @patch("play_release.time.sleep")
    def test_resume_upload_after_timeout(self, sleep):
        request = Mock()
        bundle = {"versionCode": 32}
        request.next_chunk.side_effect = [(None, None), TimeoutError(), (None, bundle)]
        self.assertEqual(upload_bundle(request), bundle)
        self.assertEqual(request.next_chunk.call_count, 3)
        sleep.assert_called_once()

    def test_uploaded_code_outside_tracks(self):
        self.assertEqual(choose([], "new", 0, [27, 32]), ("build", 33))

    def test_conflicting_rollout(self):
        with self.assertRaises(ValueError):
            choose([track("internal", "old", 17, "inProgress")], "abc", 0)

    def test_code_limit(self):
        with self.assertRaises(ValueError):
            choose([track("internal", "old", 2100000000)], "abc", 0)
