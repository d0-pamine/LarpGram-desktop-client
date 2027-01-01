<p align="center">
  <img src="media/readme/larpgram-banner.png" alt="LarpGram — Your conversations. Your server." width="880">
</p>

# 💻 LarpGram for Desktop

**Your conversations. Your server.**

LarpGram for Desktop is a fast, familiar messenger built for the LarpGram
network. Sign in to the **LarpGram Server** or to the official **Telegram**
network — separate accounts, separate data, one comfortable app. Private by
design, easy to use, and built to stay yours.

> 🪟 **Available now for Windows** — Linux and macOS builds are coming soon.
> Grab a build from the
> [Releases](https://github.com/d0-pamine/LarpGram-desktop-client/releases)
> tab. The LarpGram Server is live at `217.18.90.81:2398`, and the website is
> at [217.18.90.81:2401](http://217.18.90.81:2401).

> 🧪 **Public beta.** LarpGram is in active beta — expect rough edges,
> occasional bumps on the server, and features that still change. Your
> feedback decides what comes next.

> 🔓 **Open source.** LarpGram for Desktop is open source under the GPL v3
> with the OpenSSL exception — read it, audit it, and build it yourself right
> here. The builds in Releases are the official ones.

> 🔗 Built on **MTProto API layer 237**, on top of Telegram Desktop `v7.5.2`.

---

## 📥 Download

Builds live in the
[Releases](https://github.com/d0-pamine/LarpGram-desktop-client/releases) tab.
Windows builds are available now; Linux and macOS packages are coming soon.
Every release ships a `SHA256SUMS` file next to the downloads.

| Platform | File | What it is |
|---|---|---|
| 🪟 Windows | `LarpGram-setup-x64.exe` | **The installer — pick this one.** Installs for your Windows user only, no admin rights: Start menu and desktop shortcuts, `tg://` and `oprag://` links, an entry in *Apps & features* to remove it. Already using `LarpGram.exe`? Setup offers to copy your accounts and settings over. Windows 10/11 x64. |
| 🪟 Windows, portable | `LarpGram.exe` | **The client itself, no installer** — put it in a folder of its own and run it; it keeps its data next to itself. Windows 10/11 x64, built against Qt 6 like the official Windows client. |
| 🐧 Ubuntu / Debian | `LarpGram.deb` | A real distro package for **Ubuntu 18.04+ / Debian 10+** — installs to `/usr/bin`, adds the app-menu entry with proper icons, the `tg://` and `oprag://` link handlers, and a D-Bus activation service. Install with `sudo apt install ./LarpGram.deb`. |
| 🐧 Fedora / RHEL | `LarpGram.rpm` | The same package for **Fedora and Red Hat Enterprise Linux 9+ (Rocky, Alma)** — the same `/usr/bin` install, app-menu entry, icons, link handlers and D-Bus service. Install with `sudo dnf install ./LarpGram.rpm`. |
| 🐧 Any modern distro | `LarpGram` | **Not an installer — the client binary itself.** `chmod +x LarpGram && ./LarpGram` and you're in. Qt and WebRTC are bundled; it needs glibc 2.28+ and GTK 3 (present on any desktop), and loads the X11/Wayland/EGL libraries of your system at runtime. |
| 🐧 Arch, others | `LarpGram-linux-x64.tar.gz` | The same portable binary in an archive, together with `install-linux.sh` and `LICENSE`. |
| 🍎 macOS | `LarpGram-macos.dmg` | Universal build for Apple Silicon and Intel, included in releases that ship the macOS build. Open the disk image and drag LarpGram to Applications. Not notarized yet, so the first time you open it, right-click the app and choose **Open**. |

On Windows both files are the same app and both update themselves. The
installer puts it in `%LOCALAPPDATA%\Programs\LarpGram` (your accounts live
next to it in `tdata`; uninstalling asks before deleting them). Neither file is
code-signed yet, so Windows SmartScreen may say *Windows protected your PC*:
click **More info → Run anyway**.

All Linux files come out of the same portable build, so pick by taste: the
`.deb` or `.rpm` if you want LarpGram registered as an installed app, the bare
binary if you'd rather keep it self-contained or your distro is neither
Debian- nor Fedora-based. Both packages update themselves from the app, through
the system's password prompt.

`tg://` and `oprag://` links work in every case — the app registers itself as
their handler on first launch, no install step involved. What the `.deb` and
`.rpm` add is the desktop integration around that: an entry in the application
menu with the right name and icons, `LarpGram` on your `PATH`, D-Bus
activation, and a fixed install path, so the link handler doesn't break the day
you move the binary somewhere else.

### ✅ Verify your download

Compare your file's SHA-256 with its line in `SHA256SUMS` from the same
release:

```powershell
# Windows
Get-FileHash .\LarpGram-setup-x64.exe -Algorithm SHA256
```

```bash
# Linux
sha256sum --ignore-missing --check SHA256SUMS

# macOS
shasum -a 256 LarpGram-macos.dmg
```

## 🔄 Updates

The client updates itself from this repository's GitHub releases: it compares
the release tag (`v1.2.3` → version `1.2.3`) with the version it was built
with, downloads the file for your platform, verifies its size and SHA-256, and
offers the usual **Update LarpGram** button in Advanced settings. A build made
with version `0.0.0` is a local dev build and never updates itself.

Release asset names are fixed — `LarpGram.exe` on Windows, `LarpGram` on
Linux, `LarpGram.deb` and `LarpGram.rpm` for the packages, and
`LarpGram-macos.dmg` on macOS — because the in-app updater looks for exactly
those. The Windows executable replaces itself in place; `.deb` and `.rpm`
installs go through `apt` or `dnf` after the system password prompt.

## 🚀 Try it without setting up anything

The **LarpGram Server** is already built into this client — no address to
type, no key to paste, no Docker. Install the app, and on the server-selection
screen at login pick **LarpGram Server** instead of **Telegram**, then sign in
or create an account as usual.

- 🖥️ **LarpGram Server:** `217.18.90.81:2398`
- 🌍 **Website:** [217.18.90.81:2401](http://217.18.90.81:2401)

That account sits alongside your Telegram one, so you can try LarpGram without
leaving anything behind — and keep both in the same app.

## ✨ Why you'll like it

- 🌐 **Two networks, one app** — LarpGram Server and official Telegram, side by side in one client.
- 🧠 **Familiar & comfortable** — the desktop messenger you already know, with no learning curve.
- 🏠 **Self-hosted** — the LarpGram Server runs on the project's own dedicated server, not in someone else's cloud.
- 🔒 **Private** — LarpGram accounts are separate from Telegram: their own identity, their own data.
- 🛡️ **Independent** — LarpGram accounts don't depend on Telegram's infrastructure to stay online.
- ✨ **LarpGram inside** — on the LarpGram Server, Telegram Premium and Stars become **Larpmium** and **LarpGram Stars**.
- 🔄 **Self-updating** — new builds install themselves from GitHub Releases, with every download checked by size and SHA-256.
- 🪟🐧🍎 **Native & cross-platform** — the same fast C++/Qt 6 client on Windows, Linux and macOS.
- 🔓 **Open source** — GPL v3 with the OpenSSL exception; the source is right here in this repository.

## 🌐 How multi-server works

Every account is tied to a server, and you choose that server when you sign in.
LarpGram comes with two ready-to-use options:

- **LarpGram Server** — the official LarpGram network, with its own accounts, chats and data
- **Telegram** — the official Telegram network (use your normal Telegram account)

Add several accounts on either and they stay cleanly separated — different
identities, different data, one app. Separation is real, not cosmetic: each
account's cached peers, files and ids are scoped to the server they came from,
so two networks that happen to hand out the same numeric id never bleed into
each other. Official Telegram accounts still count against Telegram's own
limit (3, or up to 6 with Premium); LarpGram Server accounts aren't subject to
that — the only ceiling is the app's own **50 accounts in total**, across both
networks combined.

> 🧪 **During the beta,** the server list is locked to **LarpGram Server** and
> **Telegram**. Adding or editing other servers is disabled for now.

## 🔗 Links

LarpGram has its own link scheme, and official Telegram links keep working:

- **`oprag://`** — LarpGram links, opening in the matching LarpGram account
- **`tg://`** — official Telegram links, for your Telegram accounts

## 🧪 Beta & source code

LarpGram is in **beta**: ready for daily use, but expect rough edges, the
occasional bump on the LarpGram Server, and features that still change between
releases. Bug reports in the
[issue tracker](https://github.com/d0-pamine/LarpGram-desktop-client/issues)
are the fastest way to get things fixed.

LarpGram for Desktop is **open source** under the GPL v3 with the OpenSSL
exception — read, audit, and build it right here in this repository. LarpGram
for Android and the LarpGram Server remain closed source during the beta.

## 📦 Part of the LarpGram project

- 🏠 [LarpGram hub](https://github.com/d0-pamine/LarpGram) — downloads, FAQ and project overview
- 🖥️ **LarpGram Server** — the self-hosted server behind the network · `217.18.90.81:2398`
- 🤖 [LarpGram for Android](https://github.com/d0-pamine/LarpGram-android-client) — the mobile client
- 🌍 [Website](http://217.18.90.81:2401) — the project page
- 💻 [Desktop releases](https://github.com/d0-pamine/LarpGram-desktop-client/releases) — every LarpGram Desktop build
- 🏢 [d0-pamine on GitHub](https://github.com/d0-pamine) — the developer

## 💬 Community

- 🐞 **Bugs & ideas:** [open an issue](https://github.com/d0-pamine/LarpGram-desktop-client/issues) — attach `log.txt` from your working folder if you can
- 📢 **New builds:** watch [Releases](https://github.com/d0-pamine/LarpGram-desktop-client/releases)
- 🌍 **Website:** [217.18.90.81:2401](http://217.18.90.81:2401)

## 📄 License

Based on [Telegram Desktop](https://github.com/telegramdesktop/tdesktop) —
**GPLv3 with the OpenSSL exception** ([LICENSE](LICENSE)).

### Third-party

* Qt 6 ([LGPL](http://doc.qt.io/qt-6/lgpl.html)) slightly patched
* OpenSSL 3.2.1 ([Apache License 2.0](https://openssl-library.org/source/license/apache-license-2.0.txt))
* WebRTC ([New BSD License](https://github.com/desktop-app/tg_owt/blob/master/LICENSE))
* zlib ([zlib License](http://www.zlib.net/zlib_license.html))
* LZMA SDK 9.20 ([public domain](http://www.7-zip.org/sdk.html))
* liblzma ([public domain](http://tukaani.org/xz/))
* Google Breakpad ([License](https://chromium.googlesource.com/breakpad/breakpad/+/master/LICENSE))
* Google Crashpad ([Apache License 2.0](https://chromium.googlesource.com/crashpad/crashpad/+/master/LICENSE))
* GYP ([BSD License](https://github.com/bnoordhuis/gyp/blob/master/LICENSE))
* Ninja ([Apache License 2.0](https://github.com/ninja-build/ninja/blob/master/COPYING))
* OpenAL Soft ([LGPL](https://github.com/kcat/openal-soft/blob/master/COPYING))
* Opus codec ([BSD License](http://www.opus-codec.org/license/))
* FFmpeg ([LGPL](https://www.ffmpeg.org/legal.html))
* Guideline Support Library ([MIT License](https://github.com/Microsoft/GSL/blob/master/LICENSE))
* Range-v3 ([Boost License](https://github.com/ericniebler/range-v3/blob/master/LICENSE.txt))
* Open Sans font ([Apache License 2.0](http://www.apache.org/licenses/LICENSE-2.0.html))
* Vazirmatn font ([SIL Open Font License 1.1](https://github.com/rastikerdar/vazirmatn/blob/master/OFL.txt))
* Emoji alpha codes ([MIT License](https://github.com/emojione/emojione/blob/master/extras/alpha-codes/LICENSE.md))
* xxHash ([BSD License](https://github.com/Cyan4973/xxHash/blob/dev/LICENSE))
* QR Code generator ([MIT License](https://github.com/nayuki/QR-Code-generator#license))
* CMake ([New BSD License](https://github.com/Kitware/CMake/blob/master/Copyright.txt))
* Hunspell ([LGPL](https://github.com/hunspell/hunspell/blob/master/COPYING.LESSER))
* zxcvbn-c ([MIT License](https://github.com/tsyrogit/zxcvbn-c/blob/master/LICENSE.txt))
* twidget ([BSD 3-Clause License](https://github.com/TelegramMessenger/twidget/blob/main/LICENSE))
* litehtml ([BSD 3-Clause License](https://github.com/litehtml/litehtml/blob/master/LICENSE))
* Gumbo ([Apache License 2.0](https://github.com/google/gumbo-parser/blob/master/COPYING))
* Nova ([Mozilla Public License 2.0](https://github.com/trynova/nova/blob/main/LICENSE.md))
* FrequencyWords by Hermit Dave ([Creative Commons Attribution-ShareAlike 4.0](https://creativecommons.org/licenses/by-sa/4.0/))

---

⭐ If LarpGram is useful to you, a star on GitHub helps a lot.
