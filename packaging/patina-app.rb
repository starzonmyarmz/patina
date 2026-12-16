cask "patina-app" do
  version "@VERSION@"
  sha256 "@SHA256:patina-app-@VERSION@.zip@"

  url "https://github.com/starzonmyarmz/patina/releases/download/v#{version}/patina-app-#{version}.zip"
  name "Patina"
  desc "Polysynth that runs without a DAW"
  homepage "https://github.com/starzonmyarmz/patina"

  depends_on macos: :big_sur

  app "Patina.app"

  preflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{staged_path}}"]
  end

  uninstall quit: "com.iamdanielmarino.patina"
end
