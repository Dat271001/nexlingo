"""Select tests conservatively from the checked-out merge result."""
import json
import os
from pathlib import Path
import posixpath
import re
import subprocess
import sys
from collections import defaultdict


def git(*args):
    return subprocess.check_output(["git", *args])


def select(base, fast):
    if not fast or not re.fullmatch(r"[0-9a-f]{40}", base):
        return "full", []
    try:
        changed = set(git("diff", "--no-renames", "--name-only", "-z", base, "HEAD")
                      .decode().rstrip("\0").split("\0"))
    except subprocess.CalledProcessError:
        return "full", []
    changed = {p for p in changed if not (p.endswith(".md") and
               ("/" not in p or p.startswith("docs/")))}
    if not changed:
        return "docs", []
    if any(not Path(p).is_file() or not re.fullmatch(
            r"(?:lib/features/[\w/]+|test/features/[\w/]+_test)\.dart", p)
           or p.endswith((".g.dart", ".freezed.dart", ".config.dart")) for p in changed):
        return "full", []

    reverse = defaultdict(set)
    features = set()
    files = git("ls-files", "-z", "lib/*.dart", "test/*.dart").decode().split("\0")
    for name in filter(None, files):
        source = Path(name).read_text(encoding="utf-8")
        for directive in re.findall(r"^\s*(?:import|export|part)\s+([^;]+);", source, re.M):
            for uri in re.findall(r"""['"]([^'"]+)['"]""", directive):
                if uri.startswith("package:nexlingo/"):
                    dep = "lib/" + uri.split("/", 1)[1]
                elif ":" not in uri:
                    dep = posixpath.normpath(posixpath.join(posixpath.dirname(name), uri))
                else:
                    continue
                reverse[dep].add(name)
    seen = set()
    todo = list(changed)
    while todo:
        p = todo.pop()
        if p in seen:
            continue
        seen.add(p)
        if p.startswith(("lib/core/", "lib/shared/", "lib/app/")):
            return "full", []
        if p.startswith("lib/features/"):
            features.add(p.split("/")[2])
        todo.extend(reverse[p] - seen)
    selected = sorted(p for p in files if p.endswith("_test.dart") and
                      (p in seen or (p.startswith("test/features/") and p.split("/")[2] in features)))
    if not selected or any(not any(t.startswith("test/features/" + f + "/")
                                   for t in selected) for f in features):
        return "full", []
    return "affected", selected


if __name__ == "__main__":
    mode, tests = select(sys.argv[1], sys.argv[2] == "main-dev")
    print(f"Test impact: {mode} ({len(tests)} selected)")
    Path(os.environ["RUNNER_TEMP"], "affected.json").write_text(json.dumps(tests))
    with open(os.environ["GITHUB_OUTPUT"], "a") as output:
        print(f"mode={mode}", file=output)
