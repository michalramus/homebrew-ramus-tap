cask "curfew" do
  version "0.2.0"
  sha256 "ddab32e3291d1cfd52b00122e8a01889002dfdcbd33dd4693fb0a4377cf2f111"

  url "https://github.com/michalramus/eye-protector/releases/download/v#{version}/Curfew-v#{version}.dmg"
  name "Curfew"
  desc "Locks the screen on a schedule"
  homepage "https://github.com/michalramus/eye-protector"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: ">= :sequoia"

  app "Curfew.app"

  postflight do
    system_command "/usr/bin/xattr",
                   args: ["-dr", "com.apple.quarantine", "#{appdir}/Curfew.app"]
    system_command "#{appdir}/Curfew.app/Contents/MacOS/Curfew",
                   args:  ["--install"],
                   sudo:  true
  end

  uninstall launchctl: [
              "com.michalramus.curfew.daemon",
              "com.michalramus.curfew.agent",
            ],
            delete:    [
              "/Library/LaunchDaemons/com.michalramus.curfew.daemon.plist",
              "/Library/LaunchAgents/com.michalramus.curfew.agent.plist",
            ]

  zap trash: [
    "/Library/Application Support/Curfew",
    "~/Library/Application Support/Curfew",
  ]

  caveats <<~EOS
    Curfew locks the screen according to its schedule.
    It must stay in /Applications to work.
  EOS
end
