cask "immich-selector" do
  version "0.1.0"
  sha256 "5a1e367497d84a64265e5bf0d651c39fa2361aac2982c75f016d19f48fd1f952"

  url "https://github.com/michalramus/immich-selector/releases/download/v#{version}/Immich.Selector-v#{version}-macos.dmg"
  name "Immich Selector"
  desc "Select photos from an Immich server"
  homepage "https://github.com/michalramus/immich-selector"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: ">= :monterey"

  app "immich_selector.app"

  postflight do
    system_command "/usr/bin/xattr",
                   args: ["-dr", "com.apple.quarantine", "#{appdir}/immich_selector.app"]
  end

  zap trash: [
    "~/Library/Application Support/com.michalramus.immichSelector",
    "~/Library/Caches/com.michalramus.immichSelector",
    "~/Library/Preferences/com.michalramus.immichSelector.plist",
  ]
end
