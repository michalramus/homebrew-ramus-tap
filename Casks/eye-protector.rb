cask "eye-protector" do
  version "0.2.0"
  sha256 "6a9576637ee10994ab1618fc1942c5817b30be11a0eb61792532671772ee31a6"

  url "https://github.com/michalramus/eye-protector/releases/download/v#{version}/EyeProtector-v#{version}.dmg"
  name "Eye Protector"
  desc "Break reminder that protects your eyes"
  homepage "https://github.com/michalramus/eye-protector"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: ">= :sequoia"

  app "Eye Protector.app"

  postflight do
    system_command "/usr/bin/xattr",
                   args: ["-dr", "com.apple.quarantine", "#{appdir}/Eye Protector.app"]
  end

  zap trash: [
    "~/Library/Application Support/com.michalramus.eyeprotector",
    "~/Library/Caches/com.michalramus.eyeprotector",
    "~/Library/Preferences/com.michalramus.eyeprotector.plist",
  ]
end
