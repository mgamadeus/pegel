# Instructions for sessions in this repository

Pegel is a menu bar app (Swift, AppKit, no dependencies): audio devices, volume, AirPlay sending. The owner's own app. Until
2026-12-25 it was a folder in the owner's fork of the audio driver; its history came along.

| Read | For |
|---|---|
| [docs/pegel.md](docs/pegel.md) | what it is built to, its parts, pitfalls, build and run, signing and permissions |
| [docs/airplay.md](docs/airplay.md) | capture, sender and its protocol, the timeline, pairing, limits |
| [docs/testing.md](docs/testing.md) | every check, recipes, rules for a real Mac and home, what was checked |
| [docs/roadmap.md](docs/roadmap.md) | decisions taken, open work |
| [docs/release.md](docs/release.md) | version, Apple's notary service, publishing, the GPL part |
| [docs/research/airplay-senders/](docs/research/airplay-senders/README.md) | comparison of AirPlay senders |
| `CLAUDE.local.md` (not in Git) | the owner, this Mac, the speakers and which may be used for tests, credentials by name, open points |

**The driver** "Proxy Audio Device" lives in `mgamadeus/proxy-audio-device` (branch `mg/fixes`, `docs/driver.md` there). Pegel
talks to it only through `ProxyControl.swift`; a change of that protocol concerns both. `$DRIVER` in the docs is its checkout.

## Skills

| Skill | For |
|---|---|
| `pegel-build-run` | build, install, start at login, screenshot of the menu, reading the log |
| `airplay-check` | checking the AirPlay path without ears |
| `release` | notarised build, publishing |
| `handover` | ending a piece of work: which page to update, the check for personal data, the commit |

## Rules

- **Never run `sudo`, never answer a permission prompt of the system.** Those are the owner's steps.
- **Sound is real here.** Read the output level before anything plays; test tones at −30 dBFS; real speakers get silence
  wherever possible, and only the speakers named in `CLAUDE.local.md`. If that file is missing, ask first.
- **Only your own processes.** End what you started by PID. `pkill -x Pegel` is the widest pattern allowed, never `pkill -f`.
- **Leave the Mac as it was:** default output and input, the driver's target, the level, one running Pegel, no leftover senders.
- **Say how a thing was checked.** An agent cannot hear: "the protocol shows" and "the owner heard" are different.
- **Native menu only.** The owner turned down a drawn window.
- Commit after each finished piece of work, in English, with the page it changes brought in line; then push. No force, no
  rewriting. The repository is public: check for personal data first (skill `handover`). Publishing a release needs the owner's
  word each time.
