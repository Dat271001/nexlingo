#!/bin/sh
set -eu

# Symbol publication is independent of runtime collection/privacy approval.
if [ "${CRASHLYTICS_UPLOAD_SYMBOLS:-NO}" != "YES" ]; then
  echo "note: Crashlytics symbol upload disabled (CRASHLYTICS_UPLOAD_SYMBOLS=NO)."
  exit 0
fi
if [ "${PLATFORM_NAME:-}" != "iphoneos" ] || [ "${CONFIGURATION:-}" = "Debug" ]; then
  exit 0
fi

uploader="${PODS_ROOT:-}/FirebaseCrashlytics/upload-symbols"
if [ ! -x "$uploader" ]; then
  uploader="${BUILD_DIR%/Build/*}/SourcePackages/checkouts/firebase-ios-sdk/Crashlytics/upload-symbols"
fi
if [ ! -x "$uploader" ]; then
  echo "error: Firebase Crashlytics upload-symbols is missing; resolve native dependencies."
  exit 1
fi

plist="$TARGET_BUILD_DIR/$UNLOCALIZED_RESOURCES_FOLDER_PATH/GoogleService-Info.plist"
app_id=$(/usr/libexec/PlistBuddy -c 'Print :GOOGLE_APP_ID' "$plist")
runner_dsym="$DWARF_DSYM_FOLDER_PATH/$DWARF_DSYM_FILE_NAME"
if [ ! -d "$runner_dsym" ]; then
  echo "error: Runner dSYM missing; enable DWARF with dSYM File for this configuration."
  exit 1
fi
for dsym in "$runner_dsym" "$DWARF_DSYM_FOLDER_PATH/App.framework.dSYM"; do
  if [ -d "$dsym" ]; then
    "$uploader" --build-phase --validate -ai "$app_id" -- "$dsym"
    "$uploader" --build-phase -ai "$app_id" -- "$dsym"
  fi
done
