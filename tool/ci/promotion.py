"""Prove source validation before reusing it for a promotion PR."""
import json
import os
import re
import subprocess
from pathlib import Path


def api(path):
    repo = os.environ["GITHUB_REPOSITORY"]
    return json.loads(subprocess.check_output(["gh", "api", f"repos/{repo}/{path}"]))


def tree(ref):
    return subprocess.check_output(["git", "rev-parse", ref + "^{tree}"], text=True).strip()


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def successful_run(event, sha, branch, prefix="", after=None):
    repo = os.environ["GITHUB_REPOSITORY"]
    runs = api(f"actions/workflows/ci.yml/runs?event={event}&head_sha={sha}&per_page=100")
    run = next((r for r in runs["workflow_runs"]
                if r["head_branch"] == branch and r["head_sha"] == sha
                and r["event"] == event and r["path"] == ".github/workflows/ci.yml"
                and (r.get("head_repository") or {}).get("full_name") == repo
                and r["display_title"].startswith(prefix)), None)
    if not run and prefix:
        return None  # Legacy PR or missing proof: run the full integration suite.
    if event == "push" and run and run["status"] == "completed" and run["conclusion"] != "success":
        # A manual recovery must have run the same tests AND actually published this SHA.
        return successful_run("workflow_dispatch", sha, branch, after=run["updated_at"])
    require(run and run["status"] == "completed" and run["conclusion"] == "success",
            f"Require successful {event} CI on {branch} at {sha}.")
    if after:
        require(run["created_at"] >= after, "Recovery must follow the failed push run.")
    jobs = api(f"actions/runs/{run['id']}/jobs?filter=latest")["jobs"]
    passed = {job["name"]: job for job in jobs if job["conclusion"] == "success"}
    check = passed.get("Format, Analyze, Test, Build")
    require(check, "Missing successful required check.")
    if event in ("push", "workflow_dispatch"):
        require(any(s["name"] == "Test" and s["conclusion"] == "success"
                    for s in check["steps"]), "Staging tests did not run.")
        require("Publish Google Play Internal Testing" in passed, "Internal release not verified.")
        if os.environ.get("TESTFLIGHT_ENABLED", "").lower() == "true":
            require("Publish TestFlight" in passed, "TestFlight release not verified.")
    print(f"Verified {run['html_url']}")
    return run["display_title"]


def development_verified(sha):
    # GitHub indexes PR runs by head SHA, even though checkout tests refs/pull/N/merge.
    prs = [p for p in api(f"commits/{sha}/pulls") if p["merged_at"]
           and p["merge_commit_sha"] == sha and p["base"]["ref"] == "main-dev"
           and p["base"]["repo"]["full_name"] == os.environ["GITHUB_REPOSITORY"]]
    if len(prs) != 1:
        return False
    pr = prs[0]
    head = pr["head"]
    if (head.get("repo") or {}).get("full_name") != os.environ["GITHUB_REPOSITORY"]:
        return False
    prefix = f"PR #{pr['number']} into main-dev at "
    title = successful_run("pull_request", head["sha"], head["ref"], prefix)
    if not title:
        return False
    merge = title[len(prefix):]
    if not re.fullmatch("[0-9a-f]{40}", merge):
        return False
    try:
        tested = api(f"git/commits/{merge}")
    except subprocess.CalledProcessError:
        return False  # Synthetic merge object expired. Validate the actual integration.
    return ([p["sha"] for p in tested["parents"]] == [pr["base"]["sha"], head["sha"]]
            and tested["tree"]["sha"] == tree(sha))


def scope(pr):
    source = {"staging": "main-dev", "main": "staging"}[pr["base"]["ref"]]
    head = pr["head"]
    require(head["ref"] == source and head["repo"]["full_name"] == os.environ["GITHUB_REPOSITORY"],
            f"Promotion requires this repository's {source} branch.")
    sha = head["sha"]
    require(api(f"git/ref/heads/{source}")["object"]["sha"] == sha, "Stale source branch.")
    if source == "staging":
        successful_run("push", sha, source)
    elif not development_verified(sha):
        return "full"
    return "verified" if tree("HEAD") == tree(sha) else "full"


if __name__ == "__main__":
    event = json.loads(Path(os.environ["GITHUB_EVENT_PATH"]).read_text())
    mode = scope(event["pull_request"])
    print(f"Promotion scope: {mode}")
    with open(os.environ["GITHUB_OUTPUT"], "a") as output:
        print(f"mode={mode}", file=output)
