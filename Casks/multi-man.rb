require (Tap.fetch("uatec/tools").path/"lib/private_strategy").to_s

cask "multi-man" do
  version "0.1.0"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"

  url "https://github.com/uatec/multi-man/releases/download/v#{version}/multi-man-macos-arm64.zip",
      using: PrivateGitHubDownloadStrategy
  name "multi-man"
  desc "Share one keyboard and mouse across several machines"
  homepage "https://github.com/uatec/multi-man"

  depends_on arch: :arm64
  depends_on :macos

  app "multi-man-ui.app"
  binary "#{appdir}/multi-man-ui.app/Contents/MacOS/kvmd"

  postflight do
    system_command "/usr/bin/xattr",
                   args: ["-r", "-d", "com.apple.quarantine", "#{appdir}/multi-man-ui.app"]

    if File.exist?("/tmp/multi-man_restart_required")
      system "/usr/bin/open", "#{appdir}/multi-man-ui.app"
      FileUtils.rm("/tmp/multi-man_restart_required")
    end
  end

  uninstall_preflight do
    if system "/usr/bin/pgrep", "-q", "-x", "multi-man-ui"
      File.write("/tmp/multi-man_restart_required", "")
      system "/usr/bin/pkill", "-x", "multi-man-ui"
    end
    system "/usr/bin/pkill", "-x", "kvmd"
    10.times do
      break unless system "/usr/bin/pgrep", "-q", "-x", "multi-man-ui|kvmd"

      sleep 0.5
    end
  end

  zap trash: [
    "~/.config/multi-man",
    "~/Library/LaunchAgents/multi-man-ui.plist",
    "~/Library/WebKit/com.uatec.ui",
  ]

  caveats <<~EOS
    Grant Accessibility to multi-man-ui in System Settings > Privacy & Security.
    The app isn't signed with a Developer ID, so macOS may ask again after an upgrade.
  EOS
end
