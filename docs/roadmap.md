# Decisions and open work

State of 2026-12-25. Finished items are removed from the open lists; what they showed is in
[testing.md](testing.md) and in the page of the part.

## Decided

| What | Decision | By |
|---|---|---|
| Name of the app | Pegel | owner, 2026-12-13 |
| Surface | the system's own menu (`NSMenu`, glass, native slider and switch), not a drawn window | owner, 2026-12-13, after seeing a drawn one |
| Look | round badges, the active device in the app's own green; the first screenshot was approved | owner, 2026-12-13 |
| Where it lives | own repository `mgamadeus/pegel`, `~/Development/Apps/Pegel`; until 2026-12-25 a folder in the driver's fork | owner, 2026-12-25 |
| Handing it out | public, notarised by Apple, fixed download address on GitHub | owner, 2026-12-25 |
| Languages | German and English by system language | recommended, built that way, not objected to |
| Driver first, then AirPlay | "driver corrections, then the quick AirPlay wins" | owner, 2026-12-13 |
| AirPlay | Pegel sends itself; switching through the system stays as an option | owner, 2026-12-13 |
| AirPlay sender | `cliairplay`, after comparing five projects | agent, on the owner's order to pick the best and build it |
| App icon | a volume knob with a green arc on dark glass, chosen from three drafts (`design/logo/`) | owner, 2026-12-13 |
| Menu bar | the same knob instead of the system's speaker symbol; drawn in code, the arc follows the level, struck through when muted; the AirPlay symbol while sending | owner asked for the knob, 2026-12-13; the rest built that way |
| Undocking | when the proxy's target is gone the app moves to the Mac's speakers by itself and returns when it is back | owner asked for it, 2026-12-15 |
| AirPods | put on: the output moves to them; both taken out: back to the output before | owner asked for it, 2026-12-30, and tested it |
| Taking AirPods out ends playback | right as it is (it could be something private); macOS pauses the player, not Pegel | owner, 2026-12-30 |
| Where the app runs from | `/Applications/Pegel.app`, installed by `scripts/install-local.sh`, starting at login | owner, 2026-12-13 |

## The owner still has to decide

1. **Retire upstream's settings app** once Pegel can set buffer size and device name.
2. **A way to get the driver** for people who need it (devices without a level control): it is built and installed from
   its own repository so far, with `sudo`. Pegel works without it for every other device.

## Open: needs the owner's ears or hands

- Two real speakers with real audio: in step, the gap when one is corrected.
- Whether the Mac is silent while sending, and the volume keys in daily use.
- Pairing the Apple TV (never run against a real one).
- Sleep and wake while sending.
- The problem this all started with: no sound after the subwoofer is switched on, cured only by
  re-plugging the interface. Not seen again since, not explained. The interface hangs on the display's USB
  hub; plugging it into the Mac directly is the first thing to try. When it happens:
  `sudo killall coreaudiod` instead of re-plugging, and read the driver's log lines
  (`/usr/bin/log show --last 10m --predicate 'process CONTAINS "Core Audio Driver"'`).

## Open: Pegel

In the order that seems most useful.

1. **Buffer size and device name in the menu** (or a small settings sheet), so the old settings app can go.
2. **Behaviour after sleep** while sending: the engine retries with growing pauses, untested.
3. **A setting for the AirPlay delay** (`delayMs`, now fixed at 500): lower for speech, higher for safety.
   Open with the owner: menu entry or a sheet, which steps. The sender wants at least 250 ms of lead.
4. **Say why a speaker is missing or failed** more precisely than one line under its name; an entry to
   forget a pairing.
5. From the first concept, not started: level meter of the active microphone, shortcuts for favourite
   devices, sample rate, a hint when the target device is gone.
6. A player that does not pause when AirPods are taken out goes on through the speakers. Asked the owner on 2026-12-30
   whether Pegel should mute then; no answer yet.
7. Tighter sync (PTP) for two speakers in one room: needs a helper running as root. Only if the owner asks.

## Not worth doing, and why

- The private AVFoundation API for AirPlay routing: needs entitlements that get a Developer ID binary killed.
- Removing the flash of the system menu on the system way: not possible there; it is the reason for the own
  sender.
