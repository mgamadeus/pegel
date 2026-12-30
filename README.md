<img src="design/logo/pegel-b-1024.png" width="128" alt="">

# Pegel

A macOS menu bar app for sound: switch output and input device, set the volume, and send the Mac's sound to several AirPlay
speakers at once. macOS 14.4 or later, Apple silicon.

## Download

**[Download Pegel](https://github.com/mgamadeus/pegel/releases/latest/download/Pegel.zip)** (always the newest version)

Unpack it, move Pegel to Applications, open it. It is signed and checked by Apple. There is no automatic update.

## What it does

- **Switch devices** from one menu, with the level remembered per device.
- **AirPods:** the sound moves to them when you put them on and back when you take them out; the player is paused
  first (a switch in the menu).
- **AirPlay to several speakers at once**, in step, each with its own level, about half a second behind the Mac. The Mac itself
  is silent meanwhile; the volume keys move all speakers together. An Apple TV wants a pairing with a code first.
- **Volume keys for interfaces that have none** (many USB audio interfaces): needs the driver "Proxy Audio Device" from
  [mgamadeus/proxy-audio-device](https://github.com/mgamadeus/proxy-audio-device/tree/mg/fixes), which has to be built and installed
  separately. Everything else works without it.

macOS asks for *System Audio Recording* and *Local Network* when AirPlay is first used, and for *Accessibility* only if the
switch "Switch through macOS" is on. *Bluetooth* is for noticing when AirPods are worn. The interface is German or English, after the system's language.

## Build

`scripts/install-local.sh` builds and installs into /Applications (needs Xcode).
For agents and contributors: [CLAUDE.md](CLAUDE.md), [docs/](docs/).

## Licence

Pegel is released into the public domain ([LICENSE](LICENSE)). The app contains `cliairplay` from
[Music Assistant](https://github.com/music-assistant/airplay-cli), a separate program under GPL-3.0; its licence and notices
are in the app, its source is at the version named in `scripts/fetch-cliairplay.sh`.
