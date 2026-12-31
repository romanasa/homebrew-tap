#!/bin/bash
# Only run the real installer and interrupt audio on a disposable runner.
set -euo pipefail
[[ ${RUNNER_ENVIRONMENT:-} == github-hosted && ${RUNNER_OS:-} == macOS ]]
case "$1" in install|reinstall|upgrade) ;; *) exit 2 ;; esac

bridge_pid() {
    launchctl print system/local.haleq.bridge 2>/dev/null | awk '$1=="pid" && $2=="=" {print $3; exit}'
}
previous=$(pgrep -x coreaudiod || true)
previous_bridge=$(bridge_pid || true)
log="$RUNNER_TEMP/brew-$1.log"
brew "$1" --cask romanasa/tap/overtone 2>&1 | tee "$log"

current=$(pgrep -x coreaudiod)
echo "Core Audio PID before $1: ${previous:-none}, after: $current"
for pid in $previous; do
    if grep -Fxq "$pid" <<<"$current"; then echo "Core Audio was not restarted"; exit 1; fi
done
launchctl print system/local.haleq.bridge | grep -E '^[[:space:]]*(path|state|pid|program) ='
current_bridge=$(bridge_pid)
echo "Bridge PID before $1: ${previous_bridge:-none}, after: $current_bridge"
[[ -n "$current_bridge" && "$current_bridge" != "$previous_bridge" ]]
"$APP/Contents/Helpers/Player" list | tee "$RUNNER_TEMP/devices"
grep -F '48000 Hz  OUT 2  IN 0  [Overtone]' "$RUNNER_TEMP/devices"
# Require the XPC handshake on machines with a playable output. Intel VMs
# with only Null Audio Device and Overtone have no physical destination.
"$APP/Contents/Helpers/Player" check || {
    [[ $? == 8 ]]
    grep -q 'Null Audio Device' "$RUNNER_TEMP/devices"
    if grep -E 'OUT [1-9]' "$RUNNER_TEMP/devices" | grep -Fv -e 'Null Audio Device' -e '[Overtone]'; then exit 1; fi
    echo 'No physical output on this host. HAL and Bridge verified, skipping playback destination.'
}
if grep -F 'Warning: Overtone' "$log"; then exit 1; fi
grep -Fq 'Overtone audio output is ready.' "$log"
