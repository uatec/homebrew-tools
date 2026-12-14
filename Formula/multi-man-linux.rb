require (Tap.fetch("uatec/tools").path/"lib/private_strategy").to_s

class MultiManLinux < Formula
  desc "Share one keyboard and mouse across several machines"
  homepage "https://github.com/uatec/multi-man"
  url "https://github.com/uatec/multi-man/releases/download/v0.1.0/multi-man-linux-x86_64.tar.gz",
      using: PrivateGitHubDownloadStrategy
  version "0.1.0"
  sha256 "ca5305a9713674714feeb967f440929cd9a5631e4fd30568cef4298f24d9c429"

  depends_on arch: :x86_64
  depends_on :linux

  def install
    # The app looks for kvmd next to its own executable.
    bin.install "multi-man-ui", "kvmd"

    icons = { "32x32" => "32x32", "128x128" => "128x128", "128x128@2x" => "256x256", "icon" => "512x512" }
    icons.each do |file, size|
      (share/"icons/hicolor/#{size}/apps").install "icons/#{file}.png" => "multi-man-ui.png"
    end

    (share/"applications/multi-man-ui.desktop").write <<~EOS
      [Desktop Entry]
      Type=Application
      Name=multi-man
      Comment=Share one keyboard and mouse across machines
      Exec=#{opt_bin}/multi-man-ui
      Icon=#{opt_share}/icons/hicolor/512x512/apps/multi-man-ui.png
      StartupWMClass=multi-man-ui
      Categories=Utility;
      Terminal=false
    EOS
  end

  def caveats
    <<~EOS
      Uses your distro's WebKitGTK 4.1 and GTK 3 (webkit2gtk-4.1 on Arch,
      libwebkit2gtk-4.1-0 on Debian and Ubuntu), and needs glibc 2.39 or newer.

      If multi-man isn't in your app launcher, link its entry:
        mkdir -p ~/.local/share/applications
        ln -sf #{opt_share}/applications/multi-man-ui.desktop ~/.local/share/applications/

      After an upgrade, quit multi-man from the tray and start it again.
    EOS
  end

  test do
    assert_match "kvmd", shell_output("#{bin}/kvmd ctl help 2>&1")
  end
end
