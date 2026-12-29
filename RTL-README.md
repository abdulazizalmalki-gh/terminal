# Windows Terminal RTL (fork)

Portable Windows Terminal with working RTL rendering for Arabic, Persian,
and Hebrew. Fork of [microsoft/terminal](https://github.com/microsoft/terminal)
with the AtlasEngine BiDi patch from
[AmirAliManzar/WindowsTerminal-RTL](https://github.com/AmirAliManzar/WindowsTerminal-RTL)
(MIT), based on the Alef-Term approach.

Upstream Windows Terminal still renders RTL text reversed and disconnected.
This fork applies Unicode bidirectional ordering (UAX #9, rule L2) and Arabic
contextual shaping in the Atlas renderer via DirectWrite `AnalyzeBidi`, so
shell output, session managers, and TUIs display correctly. LTR-only lines
are unchanged.

## Download

Grab the portable ZIP from [Releases](https://github.com/abdulazizalmalki-gh/terminal/releases):
`WindowsTerminal-RTL-<version>-x64.zip` (SHA256 in `SHA256SUMS.txt`).

- Unzip anywhere, run `WindowsTerminal.exe` — no install, no admin.
- Reads your existing `%LOCALAPPDATA%\Microsoft\Windows Terminal\settings.json`.
- Side-by-side with the Store terminal; the Store copy is never modified.
- Requires Windows 10 version 2004 (19041)+ or Windows 11, x64.
- Unsigned Dev-branding build: SmartScreen may warn on first run
  ("More info" → "Run anyway").

Or one-liner install/update (Start-menu + desktop shortcuts, no admin):

```powershell
irm https://raw.githubusercontent.com/abdulazizalmalki-gh/terminal/main/install-rtl.ps1 | iex
```

Re-running the same command updates in place when a newer release exists.

## Updating upstream

```bash
git fetch upstream
git checkout feat/atlas-bidi-rtl
git merge upstream/main   # resolve Atlas conflicts if any, keep the BiDi patch
git push origin feat/atlas-bidi-rtl
git tag v<upstream-version>-rtl.<n> && git push origin v<upstream-version>-rtl.<n>
```

Pushing a `v*` tag triggers `.github/workflows/release.yml`, which builds
x64 Release on `windows-2025-vs2026` and publishes the Release with the
portable ZIP, MSIX, and `SHA256SUMS.txt`. Day-to-day pushes to the branch run
the trimmed x64 Build workflow (`.github/workflows/build.yml`).

## Attribution

- Renderer patch: [AmirAliManzar/WindowsTerminal-RTL](https://github.com/AmirAliManzar/WindowsTerminal-RTL) (MIT)
- Arabic-first shaping policy reference: [almodhfer/alef-term](https://github.com/almodhfer/alef-term) (MIT)
- Base: [microsoft/terminal](https://github.com/microsoft/terminal) (MIT)

Binaries are modified Windows Terminal builds, subject to the MIT license.
