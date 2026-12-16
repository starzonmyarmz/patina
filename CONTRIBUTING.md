# Contributing to Patina

## Layout

| Path | What |
|---|---|
| `plugin/src/params.rs` | The parameter table: IDs, ranges, defaults. Single source of truth. |
| `plugin/src/engine/` | DSP: band-limited oscillators, filters, envelopes, LFOs, voices. |
| `plugin/src/lib.rs` | nice-plug wrapper: MIDI handling, sample-accurate event splitting. |
| `plugin/src/layout.rs` | Which parameter sits under each of the 16 knobs on each page. |
| `plugin/src/library.rs` | Preset keys, favorites, saving and deleting user presets. |
| `plugin/src/bridge.rs` | The editor's message protocol: values, presets, session, compare. |
| `plugin/src/editor.rs` | The webview window and keyboard forwarding. |
| `ui/index.html` | The whole interface: plain HTML, CSS and JavaScript. |
| `plugin/src/minilab.rs` | MiniLab CC numbers and relative encoder decoding. |
| `plugin/src/controls.rs` | Hardware state shared by the audio thread, the GUI-thread task and the editor. |
| `plugin/src/macros.rs` | Per-preset macro matrix. |
| `plugin/src/presets.rs` | Preset format, factory bank, user preset files, the session saved with projects. |
| `plugin/tests/engine.rs` | Offline render tests and the CPU benchmark. |
| `presetgen/` | Factory bank generator and quality gate. |
| `app/` | The Mac app: device choice, then nice-plug's standalone wrapper. |
| `plugin/src/app.rs` | What the editor needs from the app: device lists, relaunch, saving the sound. |

## Test

```sh
cargo test --workspace
cargo test --release -p patina --test engine -- --ignored --nocapture   # CPU budget
scripts/clap-validator.sh target/bundled/Patina.clap
```

## Working on the UI

```sh
cargo run -p patina --example ui_mock         # writes ui/dev/mock.json
cd ui && python3 -m http.server 8765         # open http://localhost:8765
```

Outside the plugin the page talks to a mock bridge built from the real
parameter table, page layout and factory bank.

## Factory presets

```sh
cargo run --release -p presetgen
```

Rewrites `presets/factory.json`, which is compiled into the plugin. The
generator starts from hand-designed archetypes in
`presetgen/src/archetypes.rs`, makes seeded variations, assigns each
category's macros, then renders every preset through the engine: it
rejects silent, broken or DC-offset presets, sets each one's volume to the
same loudness, and checks that all macros at full stay clean.

## Curating the factory bank

Shift A in the editor turns on audition mode. The plugin loops a short
phrase that suits the preset's category (it follows the host tempo, and
plays with the transport stopped), and the page keys become **keep**,
**tweak**, **cut**, **replay**, **skip** and **exit** (k, t, c, r, n).
Rating moves on to the next preset; **skip** jumps to the next unrated one,
and the browser gets an Unrated filter. On the MiniLab, pad bank 2 does the
same.

Rate a **tweak** after turning knobs and the edited sound is kept with the
verdict. Verdicts go to `~/Library/Application Support/Patina/ratings.json`.
The generator merges them into `presets/ratings.json` (commit that file),
drops every cut preset, applies tweaks that carry an edit, and lists the
tweaks still waiting for one:

```sh
cargo run --release -p presetgen
```

Verdicts are keyed by preset name, so changing the generator can orphan
them; it warns about any that no longer match. Clearing a verdict in the
plugin doesn't clear one already merged into the repo: edit
`presets/ratings.json` for that.

## CI and releases

- `check.yml` runs `cargo fmt --check`, clippy and the tests on PRs and
  pushes to main, and skips changes that only touch docs or packaging.
  Pushes to main also build the macOS and Windows bundles and run
  clap-validator on each.
  `changelog.yml` checks that a PR with `feat`, `fix` or
  `perf` commits adds lines to `CHANGELOG.md`.
- `scripts/release` releases: it works out the version from the commits
  since the last release (breaking → major; `feat` → minor; `fix`, `perf`,
  `revert` → patch), finalizes `CHANGELOG.md`, commits, tags `vX.Y.Z` and
  pushes. Add `--dry-run` to only look. Breaking means anything that breaks
  saved projects or presets, such as renaming or removing a parameter ID or
  changing a parameter's range.
- `release.yml` runs on that tag. It checks the tag matches `Cargo.toml`,
  builds a universal macOS bundle and a Windows bundle, validates both,
  builds the universal Mac app in its own job, and publishes
  `patina-X.Y.Z.zip` with `INSTALL.txt`, `patina-app-X.Y.Z.zip` and
  `SHA256SUMS`, with the
  changelog section as the notes. A version with a suffix, like
  `1.2.0-beta.1`, is published as a prerelease. The Mac app isn't released;
  `scripts/install.sh` builds it locally.
