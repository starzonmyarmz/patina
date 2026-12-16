cask "patina" do
  version "@VERSION@"
  sha256 "@SHA256:patina-@VERSION@.zip@"

  url "https://github.com/starzonmyarmz/patina/releases/download/v#{version}/patina-#{version}.zip"
  name "Patina"
  desc "A polysynth plugin (VST3 + CLAP) and Mac app in Rust"
  homepage "https://github.com/starzonmyarmz/patina"

  vst3_plugin "macOS/Patina.vst3"
  artifact "macOS/Patina.clap", target: "~/Library/Audio/Plug-Ins/CLAP/Patina.clap"

  preflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{staged_path}}"]
  end
end
