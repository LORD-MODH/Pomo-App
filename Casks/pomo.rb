cask "pomo" do
  version "0.2.0"
  sha256 "9b7b24dbbaf4ef1c218593db7df4bd5cbacbf043140a6e4014e3f49075756a80"

  url "https://github.com/LORD-MODH/Pomo-App/releases/download/v#{version}/Pomo-macOS-arm64.dmg"
  name "POMO"
  desc "Native Pomodoro timer with themes, ringtones, and stats"
  homepage "https://github.com/LORD-MODH/Pomo-App"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: ">= :sequoia"
  depends_on arch: :arm64

  app "Pomo.app"
end
