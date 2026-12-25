# Updates

LarpGram updates itself from its own GitHub releases. Upstream's updater is
not used, and must not be: see [Why not upstream's](#why-not-upstreams).

## How it works

1. The client reads the release feed — by default
   `https://api.github.com/repos/d0-pamine/LarpGram-desktop-client/releases/latest`.
2. It parses the tag (`v1.2.3` → `1.2.3`, compared as the code `1002003` = 1 × 1000000 + 2 × 1000 + 3) and compares it with the
   `LARPGRAM_BUILD` it was compiled with.
3. If the release is newer, it downloads the asset for this platform:
   `LarpGram.exe` on Windows, `LarpGram-macos.dmg` on macOS, the bare
   `LarpGram` binary on Linux (`LarpGram.deb` for a .deb install,
   `LarpGram.rpm` for an .rpm install).
4. It checks the size and the SHA-256 that GitHub publishes for the asset,
   then stages the file in `<working dir>/larpgram-update/`. On macOS the
   dmg is mounted (`hdiutil attach -nobrowse`), the app is copied out with
   `ditto`, the quarantine attribute is removed and the copy's signature is
   checked (`codesign --verify --deep --strict`); only the unpacked
   `LarpGram.app` stays staged.
5. The usual "Update LarpGram" button appears in Advanced settings, at the
   bottom of the chats list and on the login screen. On restart the app
   renames its own executable aside and moves the staged one into place,
   then relaunches. The leftover `.old` file is removed on a later launch.
   On macOS the same is done with the whole bundle: `LarpGram.app` becomes
   the hidden `.LarpGram.app.old` next to it, the new bundle takes its
   place, and `Contents/Frameworks/Updater` (upstream's, run with
   `-noupdate`) waits for the old process to exit and starts the new one.

No archive format of our own, no repacking: the file on the release *is* the
file that ends up installed (on macOS, the app inside it).

Everything the user sees — the progress bar, the button, the check on startup
— is upstream's UI, driven through the usual `Core::UpdateChecker` signals.
Only the transport and the apply step are ours.

## Building an updatable client

`LARPGRAM_BUILD` must carry the release version the build ships under, as
major.minor.patch:

```bash
cmake -S . -B out -DLARPGRAM_BUILD=0.1.3    # for tag v0.1.3
```

Both build scripts read it from the environment, so a release build is:

```powershell
$env:LARPGRAM_BUILD = "0.1.3"; .\build-windows.bat
```

```bash
LARPGRAM_BUILD=0.1.3 ./scripts/build-linux.sh --docker
```

It defaults to `0.0.0`, which keeps self-update off — the right thing for a local
developer build. `AppVersion` cannot be used for this: it tracks the upstream
Telegram version (7.2.2) and has nothing to do with our release numbering.

## Testing an update locally

Nothing needs to be published. `LARPGRAM_UPDATE_URL` replaces the feed, and
`scripts/fake-update-feed.py` serves one around any binary:

```bash
python scripts/fake-update-feed.py out/Release/LarpGram.exe --build 99.0.0
```

It prints the SHA-256 it computed and the URL to point the client at:

```powershell
# Windows
$env:LARPGRAM_UPDATE_URL = "http://127.0.0.1:8099/latest.json"
.\LarpGram.exe
```

```bash
# Linux
LARPGRAM_UPDATE_URL=http://127.0.0.1:8099/latest.json ./LarpGram

# macOS: the asset is the dmg
python3 scripts/fake-update-feed.py out/package/LarpGram-macos.dmg --build 99.0.0
LARPGRAM_UPDATE_URL=http://127.0.0.1:8099/latest.json \
    /path/to/LarpGram.app/Contents/MacOS/LarpGram -workdir /tmp/larpgram-test/
```

Use a separate `-workdir` when an installed LarpGram shares the machine: the
staged update lives in the working directory, and an installed copy using
the same one would apply it to itself on its next start.

Then Settings → Advanced → Check for updates. The client will report the
update, download it from the local server, stage it, and offer the restart.

What to watch in the log (`log.txt`):

```
Update Info: v99.0.0 available (running build 0), fetching LarpGram.exe.
Update Info: staged LarpGram.exe (build 99000000) for install.
Update Info: installed build 99000000 over '...\LarpGram.exe'.
```

A build with `LARPGRAM_BUILD=0.0.0` still updates while a test feed is set, so a
normal developer build is enough to exercise the whole path.

To test the failure branch, corrupt the served file after the feed has been
generated: the digest check rejects it and the update is not staged.

## Installs that cannot replace themselves

- **The Debian package.** `/usr/bin/LarpGram` belongs to dpkg; replacing it
  behind the package manager leaves its database describing a file that is no
  longer there. Detected by that exact path (with dpkg present), the client
  downloads `LarpGram.deb` instead, and the button runs
  `pkexec apt-get install -y --reinstall <file>` through the desktop's polkit
  agent, then restarts. When pkexec is missing, there is no polkit agent, or
  the prompt is declined, a box shows the error, the `sudo apt install`
  command for the downloaded file and a link to the download page.
  The package version is `LARPGRAM_BUILD` (`0.1.3`, from
  `LARPGRAM_BUILD=0.1.3 ./package-deb-linux.sh`), so every release is a newer
  package than the last. A dev package built without it (`0.0.0`) keeps the
  upstream app version.
- **The Fedora / RHEL package.** Same path, `/usr/bin/LarpGram`, but owned by
  rpm: when `rpm -qf --quiet /usr/bin/LarpGram` succeeds, the client
  downloads `LarpGram.rpm` and the button runs `pkexec dnf install -y <file>`
  (`pkexec rpm -U --replacepkgs <file>` where dnf is missing; Fedora 45's rpm
  refuses our unsigned package there, so that case ends in the box), with the same
  error box, showing `sudo dnf install <file>`. A binary at that path that rpm
  does not own keeps the .deb rule above. The package version is the same
  `LARPGRAM_BUILD` string (`LARPGRAM_BUILD=0.1.3
  ./package-rpm-linux.sh --docker` -> `larpgram-desktop-0.1.3-1.x86_64.rpm`),
  so `0.1.3` is newer than `0.1.2`. dnf installs a newer local package as an
  upgrade; a same-version file is "already installed" and the app just
  restarts.
- **Any other read-only install** (Linux: a binary in a folder this user
  cannot write; macOS: `/Applications` for a standard user, a translocated
  app, or one started from the dmg itself). The update is downloaded and
  verified as usual; the button then explains it can't install there. On
  macOS it opens the downloaded dmg in Finder to drag the app over by hand
  (that copy is quarantined like any download, so its first start asks once,
  as a fresh install does). On Linux it shows where the new binary is and
  links to the download page.
- **Flatpak and Snap.** Handled by upstream's own portal path.

Where installs land by default:

| Install | Location | Update |
|---|---|---|
| Windows `LarpGram.exe` | anywhere; `Program Files` elevates once (UAC) | self-replace |
| Windows `LarpGram-setup-x64.exe` | `%LOCALAPPDATA%\Programs\LarpGram` (per user, no UAC) | self-replace (downloads `LarpGram.exe`, like the portable one) |
| Linux portable `LarpGram` | wherever the user put it | self-replace if the folder is writable |
| Linux `LarpGram-linux-x64.tar.gz` | `install-linux.sh` puts it in `~/.local/bin` | self-replace |
| Linux `LarpGram.deb` | `/usr/bin/LarpGram` | pkexec + apt |
| Linux `LarpGram.rpm` | `/usr/bin/LarpGram` | pkexec + dnf |
| macOS `LarpGram-macos.dmg` | dragged to `/Applications` (admin user) or `~/Applications` | bundle swap |

The Windows installer (`scripts/windows-installer/LarpGram.iss`, Inno Setup)
installs the very same single `LarpGram.exe`, only per user into a writable
folder, so the updater needs nothing special for it: it downloads
`LarpGram.exe` and swaps it in place, no UAC. The version shown in *Apps &
features* is the one the installer put there; it does not follow later
self-updates (cosmetic). Running a newer installer over an installed copy
just replaces the exe and keeps `tdata`.

## Why not upstream's

Upstream's updater expects a signed `.tdupdate` archive that unpacks into a
directory tree, plus a companion `Updater` binary sitting next to the app to
perform the swap. An LarpGram release is a single self-contained executable
and ships no `Updater`, so that path cannot apply anything we publish.

It also must never run here. Its HTTP feed is `https://td.telegram.org` and
its MTP checker reads Telegram's own channels: both serve genuine Telegram
Desktop builds. `AppVersion` in this fork is the upstream version it was
rebased onto, so a current upstream release compares as newer -- and
`_other/updater_win.cpp` renames `Telegram.exe` to whatever the running
executable is called, so the swap would go through. A user would end up
running Telegram Desktop with their multi-server setup gone.

That has never shipped, because the builds were configured with
`DESKTOP_APP_DISABLE_AUTOUPDATE=ON`, which compiles the whole updater out. But
that switch is also what the LarpGram updater needs turned off: everything
hangs on `UpdaterDisabled()` -- the checker in `sandbox.cpp`, the apply step in
`launcher.cpp`, the update row in Advanced settings. Enabling our updater means
compiling upstream's back in.

So `Updater::start()` in this fork never starts `HttpChecker` or `MtpChecker`.
When the LarpGram updater is not available for an install, the client checks
nothing at all rather than falling back. That guard is the precondition for
building with the flag off, not a fix for anything that was ever released.

The flag used to live only in the local `out/CMakeCache.txt`, so a fresh
checkout would have configured itself the other way. Both build scripts now
pass it explicitly.

## Integrity

Two things are checked before a download is staged: the size, and the SHA-256
that GitHub publishes for the asset (`"digest": "sha256:..."`). Both arrive
over TLS together with the download URL.

This stops a corrupted or truncated download and a tampering CDN. It does not
stop whoever controls the GitHub account, since they can replace the asset and
its digest together. Closing that gap needs a detached signature made with a
key that never touches CI — a `SHA256SUMS` and `SHA256SUMS.sig` pair next to
the assets, with the public key compiled into the client. The release files
stay ordinary files either way; only two small ones are added. Not implemented
yet.
