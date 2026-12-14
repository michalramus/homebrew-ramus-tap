cask "curfew" do
  version "0.3.0"
  sha256 "f20f23e4be7b3bbd3915a1759353b8748c8c92b592d3acdbbf1b8d0271a02726"

  url "https://github.com/michalramus/eye-protector/releases/download/v#{version}/Curfew-v#{version}.dmg"
  name "Curfew"
  desc "Locks the screen on a schedule"
  homepage "https://github.com/michalramus/eye-protector"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :sequoia

  app "Curfew.app"

  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Curfew.app"]
    run "{{appdir}}/Curfew.app/Contents/MacOS/Curfew", args: ["--install"], sudo: true
  end

  uninstall launchctl: [
              "com.michalramus.curfew.agent",
              "com.michalramus.curfew.daemon",
            ],
            delete:    [
              "/Library/LaunchAgents/com.michalramus.curfew.agent.plist",
              "/Library/LaunchDaemons/com.michalramus.curfew.daemon.plist",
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
