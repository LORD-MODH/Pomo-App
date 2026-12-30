cask "pomo" do
  version "0.2.0"
  sha256 "eba509812b914054cd12835020a4186a8f62ea09fcb1971ef21e6d7643982283"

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
