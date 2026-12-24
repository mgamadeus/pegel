---
name: release
description: Build a notarised Pegel for other Macs - version, changelog, Apple's notary service, install of the checked bundle, tag. Use for "notarise", "release", "new version for other Macs". Publishing on GitHub only on the owner's word.
---

# Notarised release

Follow [docs/release.md](../../../docs/release.md) step by step; the exact command for this Mac is in `CLAUDE.local.md`.

Done means: `status` Accepted, `stapler validate` worked, `spctl` says "accepted, source=Notarized Developer ID", the installed
app passes the same `spctl` check, one Pegel runs, and level, output and the driver's target are as before.

Report what was published and what was not. Uploading to Apple for the check is not publishing.
