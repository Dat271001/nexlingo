#!/usr/bin/env bash
# Xcode automatic signing uses the existing Runner team and bundle ID.
set -euo pipefail
[[ "$GITHUB_REF" == refs/heads/staging ]]
[[ "$GITHUB_EVENT_NAME" == push || "$GITHUB_EVENT_NAME" == workflow_dispatch ]]
umask 077
work=$(mktemp -d "$RUNNER_TEMP/testflight.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
printf '%s' "${ASC_PRIVATE_KEY_BASE64:?}" | base64 -D > "$work/AuthKey.p8"
unset ASC_PRIVATE_KEY_BASE64
auth=(-allowProvisioningUpdates -authenticationKeyPath "$work/AuthKey.p8"
      -authenticationKeyID "${ASC_KEY_ID:?}" -authenticationKeyIssuerID "${ASC_ISSUER_ID:?}")

xcodebuild -quiet -workspace ios/Runner.xcworkspace -scheme Runner -configuration Release \
  -destination 'generic/platform=iOS' -archivePath "$work/Runner.xcarchive" "${auth[@]}" archive

# Xcode manages App Store Connect build numbers. Uploading does not submit for review.
plutil -create xml1 "$work/export.plist"
plutil -insert method -string app-store-connect "$work/export.plist"
plutil -insert destination -string upload "$work/export.plist"
plutil -insert signingStyle -string automatic "$work/export.plist"
plutil -insert manageAppVersionAndBuildNumber -bool YES "$work/export.plist"
head=$(gh api "repos/$GITHUB_REPOSITORY/git/ref/heads/staging" --jq .object.sha)
[[ "$head" == "$GITHUB_SHA" ]] || { echo "Staging advanced; refusing stale upload."; exit 1; }
xcodebuild -quiet -exportArchive -archivePath "$work/Runner.xcarchive" \
  -exportOptionsPlist "$work/export.plist" -exportPath "$work/export" "${auth[@]}"
