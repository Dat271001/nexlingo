import os
from pathlib import Path
import unittest
from unittest.mock import Mock, patch

from impact import select
from play_release import choose, upload_bundle
from promotion import scope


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

    def test_release_and_unknown_base_always_run_full_suite(self):
        self.assertEqual(select("a" * 40, False), ("full", []))
        self.assertEqual(select("", True), ("full", []))

    def test_uncertain(self):
        for p in ["lib/core/cache.dart", "pubspec.lock", ".github/workflows/ci.yml",
                  "lib/features/a/data.g.dart", "lib/features/no_tests/a.dart"]:
            self.assertEqual(self.decision(p)[0], "full")

    def test_consumers_and_own_feature(self):
        files = ["lib/features/a/data.dart", "lib/features/b/logic.dart",
                 "test/features/a/unit_test.dart", "test/features/b/widget_test.dart",
                 "test/features/c/other_test.dart"]
        self.assertEqual(self.decision(files[0], files=files), ("affected", files[2:4]))


class PromotionTests(unittest.TestCase):
    def setUp(self):
        self.repo = {"full_name": "owner/app"}
        self.merge = "a" * 40
        self.pr = {"base": {"ref": "staging"},
                   "head": {"ref": "main-dev", "repo": self.repo, "sha": "source"}}
        self.run = {"id": 42, "head_branch": "feature", "head_sha": "head",
                    "event": "pull_request", "head_repository": self.repo,
                    "path": ".github/workflows/ci.yml", "status": "completed",
                    "conclusion": "success", "html_url": "fixture",
                    "display_title": "PR #8 into main-dev at " + self.merge}
        self.jobs = [{"name": "Format, Analyze, Test, Build", "conclusion": "success",
                      "steps": [{"name": "Test", "conclusion": "success"}]}]
        self.tested = {"tree": {"sha": "same"}, "parents": [{"sha": "base"}, {"sha": "head"}]}
        self.responses = {
            "git/ref/heads/main-dev": {"object": {"sha": "source"}},
            "git/ref/heads/staging": {"object": {"sha": "source"}},
            "commits/source/pulls": [{"number": 8, "merged_at": "today", "merge_commit_sha": "source",
                                      "base": {"ref": "main-dev", "repo": self.repo, "sha": "base"},
                                      "head": {"ref": "feature", "repo": self.repo, "sha": "head"}}],
            "actions/workflows/ci.yml/runs?event=pull_request&head_sha=head&per_page=100":
                {"workflow_runs": [self.run]},
            "actions/runs/42/jobs?filter=latest": {"jobs": self.jobs},
            "git/commits/" + self.merge: self.tested,
        }
        self.enterContext(patch.dict(os.environ, GITHUB_REPOSITORY="owner/app", TESTFLIGHT_ENABLED=""))
        self.enterContext(patch("promotion.api", side_effect=self.responses.__getitem__))
        self.tree = self.enterContext(patch("promotion.tree", return_value="same"))

    def test_identical_pr_merge_and_integration_only(self):
        self.assertEqual(scope(self.pr), "verified")
        self.tree.side_effect = lambda ref: "changed" if ref == "HEAD" else "same"
        self.assertEqual(scope(self.pr), "full")
        self.tested["parents"].reverse()
        self.assertEqual(scope(self.pr), "full")

    def test_missing_tree_proof_requires_full_suite(self):
        self.tested["tree"]["sha"] = "other"
        self.assertEqual(scope(self.pr), "full")
        self.run["display_title"] = "legacy"
        self.assertEqual(scope(self.pr), "full")

    def test_reject_wrong_source_fork_or_stale_sha(self):
        for change in [{"ref": "feature"}, {"repo": {"full_name": "fork/app"}}, {"sha": "stale"}]:
            with self.assertRaises(SystemExit):
                scope({**self.pr, "head": {**self.pr["head"], **change}})

    def test_reject_failed_pending_or_skipped_checks(self):
        for status in ["failure", "cancelled", None]:
            self.run["conclusion"] = status
            with self.assertRaises(SystemExit):
                scope(self.pr)
        self.run["conclusion"] = "success"
        self.jobs[0]["conclusion"] = "skipped"
        with self.assertRaises(SystemExit):
            scope(self.pr)

    def use_staging(self):
        self.pr["base"]["ref"] = "main"
        self.pr["head"]["ref"] = "staging"
        self.run.update(event="push", head_sha="source", head_branch="staging")
        self.responses["actions/workflows/ci.yml/runs?event=push&head_sha=source&per_page=100"] = {
            "workflow_runs": [self.run]}

    def test_manual_recovery_needs_a_newer_release_for_the_same_commit(self):
        self.use_staging()
        self.run.update(conclusion="failure", updated_at="2026-01-02")
        recovery = dict(self.run, event="workflow_dispatch", conclusion="success", created_at="2026-01-01")
        self.responses["actions/workflows/ci.yml/runs?event=workflow_dispatch&head_sha=source&per_page=100"] = {
            "workflow_runs": [recovery]}
        self.jobs.append({"name": "Publish Google Play Internal Testing", "conclusion": "skipped"})
        with self.assertRaises(SystemExit):
            scope(self.pr)
        recovery["created_at"] = "2026-01-03"
        with self.assertRaises(SystemExit):
            scope(self.pr)
        self.jobs[-1]["conclusion"] = "success"
        self.assertEqual(scope(self.pr), "verified")
        recovery["head_sha"] = "stale"
        with self.assertRaises(SystemExit):
            scope(self.pr)

    def test_main_requires_successful_staging_ci_and_releases(self):
        self.use_staging()
        with self.assertRaises(SystemExit):
            scope(self.pr)
        self.jobs.append({"name": "Publish Google Play Internal Testing", "conclusion": "success"})
        self.assertEqual(scope(self.pr), "verified")
        os.environ["TESTFLIGHT_ENABLED"] = "true"
        with self.assertRaises(SystemExit):
            scope(self.pr)
        self.jobs.append({"name": "Publish TestFlight", "conclusion": "success"})
        self.assertEqual(scope(self.pr), "verified")
        self.tree.side_effect = ["merged", "source"]
        self.assertEqual(scope(self.pr), "full")
        self.jobs[0]["steps"][0]["conclusion"] = "skipped"
        with self.assertRaises(SystemExit):
            scope(self.pr)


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
