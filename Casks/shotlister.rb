cask "shotlister" do
  arch arm: "arm64", intel: "x64"

  version "0.2.0"
  sha256 arm:   "0775d3daf727053f3439d0826c5652c309ceb253b55f9eb92e3c1cdd1cf12280",
         intel: "a013c3fa867c51af6a688594b159383e0dc43c23ef45783afb2c6548af2db66b"

  url "https://github.com/michalramus/obs-shotlister/releases/download/v#{version}/shotlister-#{version}-mac-#{arch}.dmg"
  name "Shotlister"
  desc "Camera shot queue manager for live productions"
  homepage "https://github.com/michalramus/obs-shotlister"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on :macos

  app "Shotlister.app"

  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Shotlister.app"]
  end

  zap trash: [
    "~/Library/Application Support/shotlister",
    "~/Library/Preferences/com.obsqueuer.app.plist",
  ]
end
