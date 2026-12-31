cask "overtone" do
  version "1.0.0-rc.2"
  sha256 "8f6a9922de9375f1b6a2f67a297624936a2dd18ec8670245e764256123b81fba"

  url "https://github.com/romanasa/overtone/archive/refs/tags/v#{version}.tar.gz"
  name "Overtone"
  desc "System-wide parametric equalizer with headphone profiles"
  homepage "https://github.com/romanasa/overtone"

  depends_on macos: :sonoma

  # Build both packages as the invoking user. Only macOS Installer needs sudo.
  installer script: {
    executable: "/bin/bash",
    args:       ["#{staged_path}/overtone-#{version}/packaging/build.sh"],
  }
  pkg "overtone-#{version}/build/dist/Overtone-#{version}.pkg"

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
    Restart your Mac to load the audio driver, then open /Applications/Overtone.app.
    Before upgrading or uninstalling, stop EQ, select a physical output for sound
    and alerts, quit Overtone, then restart your Mac after the change.
  EOS
end
