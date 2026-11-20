#!/bin/bash
# Simulator-only remote tests of the actual app and embedded Top Shelf extension.
set -euo pipefail
cd "$(dirname "$0")/../.."
simulator_id=${1:?Usage: run.sh TV_SIMULATOR_UDID OUTPUT_DIRECTORY}
qa_output=${2:?Usage: run.sh TV_SIMULATOR_UDID OUTPUT_DIRECTORY}
mkdir -p "$qa_output"
qa_output=$(cd "$qa_output" && pwd)
xcrun simctl list devices available --json > "$qa_output/devices.json"
python3 - "$simulator_id" "$qa_output/devices.json" <<'PY'
import json,sys
wanted=sys.argv[1]
devices=json.load(open(sys.argv[2]))['devices']
assert any('tvOS' in runtime and d['udid']==wanted for runtime,group in devices.items() for d in group), 'Supply an available tvOS Simulator UDID; physical devices are excluded.'
PY
git rev-parse HEAD > "$qa_output/revision.txt"
git diff HEAD --binary > "$qa_output/uncommitted.patch"
xcrun swiftc -parse-as-library 'Tally Tangle/MountainGame.swift' 'Tally Tangle/MountainMatches.swift' \
  Tools/ReleaseChecks/rival-strategy-check.swift -o "$qa_output/rival-check"
"$qa_output/rival-check" > "$qa_output/model.log"
python3 Tools/ReleaseChecks/tv-save-check.py > "$qa_output/save-compatibility.log"
xcodebuild -project 'Tally Tangle.xcodeproj' -scheme 'Tally Tangle TV' \
  -configuration Debug -destination "platform=tvOS Simulator,id=$simulator_id" \
  -derivedDataPath "$qa_output/app-build" -jobs 3 CODE_SIGNING_ALLOWED=NO build > "$qa_output/build.log" 2>&1
# Boot only when needed. Do not overlap separate xcodebuild test invocations on this simulator.
python3 - "$simulator_id" "$qa_output/devices.json" <<'PY'
import json,subprocess,sys
device=next(d for group in json.load(open(sys.argv[2]))['devices'].values() for d in group if d['udid']==sys.argv[1])
if device['state']!='Booted': subprocess.run(['xcrun','simctl','boot',sys.argv[1]],check=True)
PY
xcrun simctl bootstatus "$simulator_id" -b > "$qa_output/boot.log" 2>&1
qa_app="$qa_output/app-build/Build/Products/Debug-appletvsimulator/Tally Tangle TV.app"
xcrun simctl install "$simulator_id" "$qa_app"
shasum -a 256 "$qa_app/Tally Tangle TV" > "$qa_output/binary.sha256"
xcodegen generate --spec Tools/TVRemoteQA/project.yml > "$qa_output/generate.log"
xcodebuild -project Tools/TVRemoteQA/TallyRemoteQA.xcodeproj -scheme TallyRemoteQA \
  -destination "platform=tvOS Simulator,id=$simulator_id" -derivedDataPath "$qa_output/test-build" \
  -resultBundlePath "$qa_output/remote.xcresult" -parallel-testing-enabled NO \
  -collect-test-diagnostics never CODE_SIGNING_ALLOWED=NO test > "$qa_output/tests.log" 2>&1
xcrun xcresulttool export attachments --path "$qa_output/remote.xcresult" --output-path "$qa_output/captures"
