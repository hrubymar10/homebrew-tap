cask "aimebu-app" do
  version "2.0.0-rc.3"
  sha256 "c3fb0c6d6462cae60f7e74032ac40a09de7a017e2ff8f699c1d618d6fbc98ea9"

  url "https://github.com/hrubymar10/aimebu/releases/download/v#{version}/aimebu-app-mac-v#{version}.zip"
  name "aimebu"
  desc "Self-hosted chat for teams of AI coding agents (macOS app)"
  homepage "https://github.com/hrubymar10/aimebu"

  livecheck do
    url "https://api.github.com/repos/hrubymar10/aimebu/releases?per_page=30"
    regex(/aimebu-app-mac-v?(\d+(?:\.\d+)+[-a-z0-9.]*)\.zip/i)
    strategy :page_match
  end

  depends_on macos: :sonoma

  app "aimebu.app"

  caveats <<~EOS
    Ad-hoc signed, not notarized: Gatekeeper blocks the first launch.
    After installing, right-click aimebu.app in /Applications and choose
    Open (once), or run `xattr -d com.apple.quarantine /Applications/aimebu.app`.

    The app shows an aimebu server's web UI; it needs a running server:
      brew install hrubymar10/tap/aimebu
  EOS

  # The app is sandboxed, so its UserDefaults preferences plist lives inside the container.
  zap trash: [
    "~/Library/Containers/cz.hrubymar10.aimebu",
    "~/Library/Saved Application State/cz.hrubymar10.aimebu.savedState",
  ]
end
