"""One Play edit, from candidate selection through validated commit."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import time

PACKAGE = "app.nexlingo"
AAB = "build/app/outputs/bundle/productionRelease/app-production-release.aab"


def choose(tracks, marker, now, uploaded_codes=()):
    def releases(track):
        return next((t.get("releases", []) for t in tracks if t["track"] == track), [])

    current = releases("internal")
    if len(current) > 1 or any(r.get("status") != "completed" or
                               len(r.get("versionCodes", [])) != 1 for r in current):
        raise ValueError("Resolve the existing draft or rollout before replacing it.")
    if any(r.get("name") == marker for r in current):
        return "done", 0
    highest = max((int(c) for t in tracks for r in t.get("releases", [])
                   for c in r.get("versionCodes", [])), default=0)
    highest = max(highest, max(uploaded_codes, default=0))
    code = max(highest + 1, now - 1_000_000_000)
    if not 0 < code <= 2_100_000_000:
        raise ValueError("Android versionCode range exhausted")
    return "build", code


def upload_bundle(request):
    retries = 0
    while True:
        try:
            _, bundle = request.next_chunk(num_retries=3)
        except (TimeoutError, ConnectionError):
            if retries >= 3:
                raise
            retries += 1
            print(f"Play upload interrupted, resuming ({retries}/3)", flush=True)
            time.sleep(2 ** retries)
            continue
        if bundle is not None:
            return bundle


def main(action):
    from google_auth_httplib2 import AuthorizedHttp
    from google.oauth2 import service_account
    from googleapiclient.discovery import build
    from googleapiclient.http import MediaFileUpload, build_http

    temp = Path(os.environ["RUNNER_TEMP"])
    plan = temp / "release-plan.json"
    creds = service_account.Credentials.from_service_account_file(
        temp / "play-service-account.json",
        scopes=["https://www.googleapis.com/auth/androidpublisher"])
    # Play can spend several minutes processing the final chunk of a signed bundle.
    # The API client configures HTTP 308 as resumable upload progress.
    http = build_http()
    http.timeout = 600
    transport = AuthorizedHttp(creds, http=http)
    edits = build("androidpublisher", "v3", http=transport, cache_discovery=False).edits()
    track = "internal"
    branch = "staging"
    if os.environ["GITHUB_REF_NAME"] != branch:
        raise ValueError("Unexpected deployment branch")
    if action == "plan":
        tree = subprocess.check_output(["git", "rev-parse", "HEAD^{tree}"]).strip()
        pieces = [tree] + [hashlib.sha256(Path(p).read_bytes()).digest()
                           for p in [".env.production", "android/app/upload-keystore.jks"]]
        # Include the signing key alias, never its password.
        alias = next(x for x in Path("android/key.properties").read_bytes().splitlines()
                     if x.startswith(b"keyAlias="))
        marker = "NexLingo " + hashlib.sha256(b"\0".join(pieces + [alias])).hexdigest()[:40]
        edit = edits.insert(packageName=PACKAGE, body={}).execute()["id"]
        args = dict(packageName=PACKAGE, editId=edit)
        tracks = edits.tracks().list(**args).execute().get("tracks", [])
        uploaded_codes = [
            int(item["versionCode"])
            for resource, field in [(edits.bundles(), "bundles"), (edits.apks(), "apks")]
            for item in resource.list(**args).execute().get(field, [])
        ]
        mode, code = choose(tracks, marker, int(time.time()), uploaded_codes)
        if mode == "done":
            edits.delete(**args).execute()
        plan.write_text(json.dumps([edit, mode, code, marker]))
        with open(os.environ["GITHUB_OUTPUT"], "a") as out:
            print(f"mode={mode}\ncode={code}", file=out)
        print(f"{track}: {mode}, versionCode={code}")
        return
    edit, mode, code, marker = json.loads(plan.read_text())
    args = dict(packageName=PACKAGE, editId=edit)
    if mode == "build":
        request = edits.bundles().upload(**args, media_body=MediaFileUpload(
            AAB, mimetype="application/octet-stream", chunksize=8 * 1024 * 1024,
            resumable=True))
        bundle = upload_bundle(request)
        if int(bundle["versionCode"]) != code:
            raise ValueError("Unexpected bundle versionCode")
    else:
        raise ValueError("Invalid release plan")
    edits.tracks().update(**args, track=track, body={"track": track, "releases": [
        {"name": marker, "status": "completed", "versionCodes": [str(code)]}
    ]}).execute()
    edits.validate(**args).execute()
    head = subprocess.check_output(["gh", "api", f"repos/{os.environ['GITHUB_REPOSITORY']}"
                                    f"/git/ref/heads/{branch}", "--jq", ".object.sha"],
                                   text=True).strip()
    if head != os.environ["GITHUB_SHA"]:
        raise ValueError("Branch advanced; refusing to commit stale Play edit")
    edits.commit(**args).execute()
    print(f"Published {track} versionCode={code}")


if __name__ == "__main__":
    main(sys.argv[1])
