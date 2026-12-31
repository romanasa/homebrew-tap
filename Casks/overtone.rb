cask "overtone" do
  version "1.0.0-rc.2"
  sha256 "8f6a9922de9375f1b6a2f67a297624936a2dd18ec8670245e764256123b81fba"

  url "https://github.com/romanasa/overtone/archive/refs/tags/v#{version}.tar.gz"
  name "Overtone"
  desc "System-wide parametric equalizer with headphone profiles"
  homepage "https://github.com/romanasa/overtone"

  depends_on macos: :sonoma

  # Only the packages built in the Caskroom use the Homebrew reload policy.
  # Keep the published Installer packages and their restart policy intact.
  installer script: {
    executable: "/bin/bash",
    args:       ["-c", <<~'BUILD', "overtone-build", "#{staged_path}/overtone-#{version}/packaging/build.sh"],
      set -eu
      echo "Overtone will restart Core Audio after installation. Finish calls and pause playback now."
      /usr/bin/sed -i '' 's/ onConclusion="RequireRestart"//' "$1"
      exec /bin/bash "$1"
    BUILD
  }
  pkg "overtone-#{version}/build/dist/Overtone-#{version}.pkg"

  postflight_steps do
    # Installer has committed the files. A failed live reload should leave
    # them installed so a normal reboot can still activate the driver.
    run "/bin/bash", args: ["-p", "-c", <<~'RELOAD'], sudo: true, print_stdout: true, must_succeed: false
      fallback() {
        echo "Warning: Overtone is installed, but $1. Restart your Mac before using EQ." >&2
        exit 0
      }
      plist=/Library/LaunchDaemons/local.haleq.bridge.plist
      label=local.haleq.bridge
      bridge=/Library/Audio/Plug-Ins/HAL/HALEQ.driver/Contents/Helpers/Bridge
      [[ -f "$plist" && ! -L "$plist" && "$(/usr/bin/stat -f %u "$plist")" == 0 &&
         "$(/usr/bin/plutil -extract Label raw -o - "$plist")" == "$label" &&
         "$(/usr/bin/plutil -extract ProgramArguments.0 raw -o - "$plist")" == "$bridge" ]] ||
        fallback "the Bridge definition could not be verified"

      # An upgrade or reinstall can leave the previous job registered.
      if job=$(/bin/launchctl print "system/$label" 2>/dev/null); then
        /usr/bin/awk -v file="$plist" '$1=="path" && $2=="=" && $3==file && NF==3 {ok=1} END {exit !ok}' <<<"$job" ||
          fallback "a different service owns the Bridge label"
        /bin/launchctl bootout system "$plist" || fallback "the previous Bridge could not be unloaded"
      fi
      /bin/launchctl bootstrap system "$plist" || fallback "Bridge could not be registered"
      echo "Overtone: restarting Core Audio…"
      /usr/bin/killall -TERM coreaudiod || fallback "Core Audio could not be restarted"
    RELOAD

    # Probe HAL as the invoking user. Never change the selected output or start EQ.
    run "/bin/bash", args: ["-c", <<~'PROBE'], must_succeed: false
      for ((i=0; i<15; i++)); do
        /bin/sleep 1
        if /Applications/Overtone.app/Contents/Helpers/Player list 2>/dev/null |
             /usr/bin/grep -Fq '48000 Hz  OUT 2  IN 0  [Overtone]' &&
           /bin/launchctl print system/local.haleq.bridge 2>/dev/null |
             /usr/bin/grep -Eq '^[[:space:]]*state = running$'; then
          exit 0
        fi
      done
      echo "Warning: Overtone did not become ready in time. Restart your Mac before using EQ." >&2
    PROBE
  end

  uninstall script: {
    executable: "/usr/sbin/installer",
    args:       [
      "-pkg", "#{staged_path}/overtone-#{version}/build/dist/Uninstall-Overtone-#{version}.pkg",
      "-target", "/"
    ],
    sudo:       true,
  }

  caveats <<~EOS
    Requires macOS 14.4 or later and the Xcode Command Line Tools.
    Install, reinstall and upgrade briefly interrupt all audio. Finish calls first.
    Open /Applications/Overtone.app when done. Restart your Mac if activation fails.
    Before upgrading or uninstalling, stop EQ, select a physical output for sound
    and alerts, and quit Overtone. Restart your Mac after uninstalling.
  EOS
end
