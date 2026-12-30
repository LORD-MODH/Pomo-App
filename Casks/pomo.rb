cask "pomo" do
  version "0.2.0"
  sha256 "a28274f66c140349c225acfbe93290a107405592fb3cc68a4ab1586f389323a7"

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
