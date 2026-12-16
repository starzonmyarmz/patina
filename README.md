# Patina

A polysynth plugin (VST3 + CLAP) and Mac app in Rust

![Patina’s editor showing the Gritty Dry Saw Lead preset](docs/screenshot-1.0.0.jpg)

The plugin runs on macOS and Windows. It's built with
[nice-plug](https://codeberg.org/RustAudio/nice-plug), pinned to
[a fork](https://github.com/starzonmyarmz/nice-plug/tree/patina) that adds one
commit: `ActivateContext::gui_context()`, so MIDI controllers can set
parameters before the editor opens.

## Download

On macOS, with [Homebrew](https://brew.sh):

```sh
brew install --cask starzonmyarmz/tap/patina
```

The cask installs the VST3 and CLAP plugins and clears the quarantine
flag, so macOS lets your DAW load them. If you installed Patina from
the zip before, delete `Patina.vst3` and `Patina.clap` from
`~/Library/Audio/Plug-Ins` first: Homebrew won't install over them.

To install all of my plugins at once, trust the tap first, so Homebrew
can load each plugin's cask:

```sh
brew trust --tap starzonmyarmz/tap
brew install --cask starzonmyarmz/tap/audio-plugins
```

On Windows, or without Homebrew, download `patina-<version>.zip` from the
[latest release](https://github.com/starzonmyarmz/patina/releases/latest). It
holds VST3 and CLAP for macOS (Apple Silicon and Intel) and Windows, and
[INSTALL.txt](INSTALL.txt), which says where to copy them and what to do when
macOS or Windows flags them as unsafe.

The Mac app (see [The app](#the-app)) is a separate download,
`patina-app-<version>.zip` on the same release, or with Homebrew:

```sh
brew install --cask starzonmyarmz/tap/patina-app
```

## Build and install on macOS

```sh
scripts/install.sh
```

Builds release bundles and copies them, ad-hoc signed, to
`~/Library/Audio/Plug-Ins/VST3` and `~/Library/Audio/Plug-Ins/CLAP`, as
`X.Y.Z-dev+<sha>` so hosts show which build is installed. In REAPER, rescan
plugins (**Preferences → Plug-ins → VST/CLAP → Re-scan**) and add **Patina**
to a track. Prefer the CLAP version.

It then runs `scripts/install-extra.sh`, which builds
`/Applications/Patina.app`, the same synth without a DAW.

## The app

The app plays through CoreAudio and takes MIDI from the MiniLab when it's
connected (otherwise the first MIDI input). **midi** lists the audio
outputs and MIDI inputs; choosing others restarts the app with them. A
device plugged in after launch shows up the next time the dialog opens.

It reopens with the sound you left: the preset, your edits and the
unsaved-changes dot. The transport always runs at 120 BPM, so synced LFOs,
delays and audition phrases use that. Quit with Cmd Q or by closing the
window.

## Using it

- **Pages**: seven keys (or 1–7 on the keyboard) switch the 16 knobs between
  Osc, Shape, Filter, Mod, FX, Macro and Arp. The screen draws whatever the last
  touched knob controls: waveform, filter curve, envelope, LFO, echoes, EQ.
- **Knobs**: drag up/down (Shift for fine), scroll, or arrow keys when
  focused. Double-click resets. Click a switch knob to toggle it.
- **Presets**: ‹ › (or [ ]) step through the browser's current filter.
  Click the preset name or **browse** to search, filter by category and
  star favorites. Arrow keys in the search box audition presets.
- **Saving**: **save** writes a user preset to
  `~/Library/Audio/Presets/Patina/User/`. Factory presets are never
  changed. The orange dot means unsaved changes; **compare** flips between
  your edit and the saved preset.

## MiniLab MK2

Store the setup in [docs/minilab-setup.md](docs/minilab-setup.md) in one of
the MiniLab’s memories with MIDI Control Center; Patina never writes to the
device. Knobs follow the page on screen, finer while knob 1 or 9 is held; bank
1 pads switch pages. Pad 8 turns knob 1 into a preset dial and knob 2 into the
browser's filter.
