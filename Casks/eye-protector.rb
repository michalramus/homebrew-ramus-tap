cask "eye-protector" do
  version "0.3.0"
  sha256 "fb343f90ee0994e5a45022605eab08770c18211c015f93d4716c6f02055d67ac"

  url "https://github.com/michalramus/eye-protector/releases/download/v#{version}/EyeProtector-v#{version}.dmg"
  name "Eye Protector"
  desc "Break reminder that protects your eyes"
  homepage "https://github.com/michalramus/eye-protector"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :sequoia

  app "Eye Protector.app"

  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Eye Protector.app"]
  end

  zap trash: [
    "~/Library/Application Support/com.michalramus.eyeprotector",
    "~/Library/Caches/com.michalramus.eyeprotector",
    "~/Library/Preferences/com.michalramus.eyeprotector.plist",
  ]
end
