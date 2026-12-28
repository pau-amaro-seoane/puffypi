<p align="center">
  <a href="https://astro-gr.org/puffypi">
    <img alt="PuffyPi logo" src="assets/puffypi-logo.svg" width="144">
  </a>
</p>
<p align="center">
  <a href="https://astro-gr.org/puffypi"><img alt="Website" src="https://img.shields.io/badge/web-astro--gr.org%2Fpuffypi-E08C30?style=flat-square" /></a>
  <a href="https://www.openbsd.org/"><img alt="OpenBSD-current" src="https://img.shields.io/badge/OpenBSD-current-F5C842?style=flat-square&logoColor=1C2A44" /></a>
  <a href="https://github.com/earendil-works/pi"><img alt="Fork of pi.dev" src="https://img.shields.io/badge/fork%20of-pi.dev-66B2D6?style=flat-square" /></a>
  <a href="LICENSE"><img alt="License: ISC / MIT" src="https://img.shields.io/badge/license-ISC%20%2F%20MIT-1C2A44?style=flat-square" /></a>
</p>

# PuffyPi

**PuffyPi** is a fork of [pi.dev](https://pi.dev) ([earendil-works/pi](https://github.com/earendil-works/pi)) adapted to build, run, and behave cleanly on **OpenBSD-current**. The only new work in this fork is the OpenBSD-current portability adaptation, the POSIX `sh` installer, and the OpenBSD Puffy mascot branding; the entire underlying agent harness, TUI, and multi-provider runtime come from upstream [pi.dev](https://pi.dev) by Mario Zechner and Earendil Works.

Project homepage: **[astro-gr.org/puffypi](https://astro-gr.org/puffypi)**

It keeps the full minimal, extensible coding agent CLI, terminal UI, unified multi-provider LLM API, and core TypeScript packages (`pi-coding-agent`, `pi-tui`, `pi-ai`, `pi-agent-core`, `pi-durable`, `chord`), preserves `~/.pi` compatibility so existing Pi configs and extensions work immediately, fixes the Linux/GNU assumptions that break on OpenBSD, replaces the Pi header logo, 3D clickable easter egg, and installer animation with OpenBSD's blowfish mascot **Puffy**, and ships a pure POSIX `/bin/sh` installer (`install-openbsd.sh`) for OpenBSD-current.

---

## Table of Contents

1. [What Differs from Upstream pi.dev](#what-differs-from-upstream-pidev)
2. [OpenBSD-current Prerequisites](#openbsd-current-prerequisites)
3. [System Limits (`login.conf`)](#system-limits-loginconf)
4. [Installation on OpenBSD-current](#installation-on-openbsd-current)
5. [Manual Step-by-Step Build](#manual-step-by-step-build)
6. [First Run, Login, and Usage](#first-run-login-and-usage)
7. [Clipboard and Terminal Notes on OpenBSD](#clipboard-and-terminal-notes-on-openbsd)
8. [Running Tests and Checks](#running-tests-and-checks)
9. [Tracking Upstream pi.dev](#tracking-upstream-pidev)
10. [Troubleshooting](#troubleshooting)
11. [License](#license)

---

## What Differs from Upstream pi.dev

Upstream `pi.dev` targets macOS, Linux, and Windows: its official `install.sh` rejects OpenBSD, and several runtime helpers and tests assume Linux or GNU utilities. PuffyPi adds:

### Runtime Fixes for OpenBSD-current
- **X11 / Wayland clipboard text and headless OSC 52** (`packages/coding-agent/src/utils/clipboard.ts`): enables `xclip`, `xsel`, `wl-copy`, `wl-paste`, display-less OSC 52 fallback, and actionable missing-tool errors on `openbsd`, `freebsd`, and `netbsd` (upstream gates these on `linux` only).
- **Clipboard image paste** (`packages/coding-agent/src/utils/clipboard-image.ts`): enables `wl-paste` and `xclip` image reads on `openbsd`, `freebsd`, and `netbsd`.
- **OpenBSD package hints for `rg` and `fd`** (`packages/coding-agent/src/utils/tools-manager.ts`): prints `Install with: pkg_add ripgrep` / `pkg_add fd` on OpenBSD instead of attempting unsupported prebuilt binary downloads.
- **BSD-safe file watcher** (`packages/durable/src/env/node-watch.ts`): defaults `openbsd`, `freebsd`, and `netbsd` to polling watches (BSD `kqueue` directory watches do not emit events for in-place writes to existing files and consume one file descriptor per directory), and uses per-directory watches rather than unsupported `fs.watch(..., { recursive: true })` whenever `mode: "native"` is explicitly requested.
- **OpenBSD `tar(1)` compatibility** (`packages/chord/src/node/plugins/install.ts`): removes GNU/bsdtar `--strip-components=1` (unsupported by OpenBSD's pax-based `/bin/tar`) by extracting into a temporary sibling directory and moving top-level directory contents into place.
- **Build compatibility with `--without-amaro` Node.js** (`ts-loader.mjs`): automatically provides an `esbuild`-backed TypeScript loader during builds if the system `node` binary was compiled without built-in TypeScript stripping (`process.features.typescript === false`). The compiled CLI bundle (`packages/coding-agent/dist/bundle/cli.js`) is plain JavaScript and runs with bare `node`.

### Puffy Branding and Installer
- **Animated Puffy installer** (`install-openbsd.sh`): pure POSIX `/bin/sh` script compatible with OpenBSD base `/bin/sh` and `/bin/ksh`, featuring a Puffy puffing-up ANSI animation, dependency checks, `ulimit` guards, and dual launchers (`puffypi` plus a `pi` symlink).
- **Puffy TUI header logo and 3D easter egg** (`packages/coding-agent/src/modes/interactive/components/pi-logo.ts`, `easter-egg-3d.ts`, `interactive-mode.ts`): renders a 6x2 half-block pixel Puffy in the startup header (with a `PuffyPi` text fallback on terminals that misalign half blocks) and lifts Puffy off the header into a spinning 3D braille puzzle when clicked.

### Test Portability Fixes
- **No GNU `tar -O`** (`scripts/preview-packages.test.mjs`): extracts `package/package.json` to a temporary directory instead of calling `tar -xOzf` (`-O` selects V7 format in OpenBSD `tar`).
- **Dynamic Unix shell discovery** (`packages/coding-agent/test/resolve-config-value.test.ts`, `packages/coding-agent/test/windows-shell-config.test.ts`, `packages/durable/test/env-node.test.ts`): searches `PATH` for `bash` and falls back to `/bin/sh` instead of hardcoding `/bin/bash`.
- **Same-tick reftable polling writes** (`packages/coding-agent/test/footer-data-provider.test.ts`): changes `tables.list` byte size on each write so stat-based polling detects rapid updates within one filesystem timestamp tick.
- **OpenBSD unit tests**: added targeted OpenBSD test cases in `clipboard.test.ts`, `clipboard-image.test.ts`, `tools-manager.test.ts`, and `env-node-conformance.test.ts`.

---

## OpenBSD-current Prerequisites

PuffyPi requires **Node.js 22.19.0 or newer**, which is available in OpenBSD-current snapshots via `pkg_add`.

Install the required and recommended packages:

```sh
doas pkg_add node ripgrep fd git
```

Optional packages depending on your environment:

```sh
# For X11 clipboard copy/paste and image pasting (inside xenodm / Xorg / cwm / i3 / etc.)
doas pkg_add xclip

# Or xsel as an alternative text clipboard helper
doas pkg_add xsel

# Optional: GNU bash (PuffyPi's bash tool automatically falls back to /bin/sh if bash is absent)
doas pkg_add bash
```

Verify your Node.js version:

```sh
node -v
# Expected: v22.19.0 or newer (for example v22.x or v24.x on OpenBSD-current)
```

Note on runtime dependencies: `@earendil-works/pi-coding-agent` has **zero** platform-specific native npm addons at runtime. Image resizing (`@silvia-odwyer/photon-node`) and sandboxing (`quickjs-wasi`) run via WebAssembly, and the build toolchain (`esbuild` and `typescript`) ships native OpenBSD x64 and arm64 binaries.

---

## System Limits (`login.conf`)

OpenBSD's default `staff` or `default` login class limits can be tight for Node.js, `npm ci`, and TypeScript builds (`openfiles` and `datasize`).

Check your current limits:

```sh
ulimit -n   # open files
ulimit -d   # data segment size (KiB)
```

Recommended minimums for smooth builds and interactive sessions:
- `openfiles-cur`: at least `2048` (default is often `512`)
- `datasize-cur`: at least `2048M` (for `npm ci` and TypeScript compilation)

If your user is in the `staff` login class, inspect `/etc/login.conf` (or create a drop-in under `/etc/login.conf.d/`) and ensure adequate limits, then rebuild the database:

```sh
doas cap_mkdb /etc/login.conf
```

Log out and back in for the new limits to take effect. For a single shell session, you can also raise the soft open-file limit directly:

```sh
ulimit -n 2048
```

---

## Installation on OpenBSD-current

### 1. Clone the repository

Using `gh` (recommended for private repos) or `git`:

```sh
gh repo clone pau-amaro-seoane/puffypi
cd puffypi
```

Or with SSH / HTTPS directly:

```sh
git clone git@github.com:pau-amaro-seoane/puffypi.git
cd puffypi
```

### 2. Run the OpenBSD installer

```sh
./install-openbsd.sh
```

What `install-openbsd.sh` does:
1. Plays the Puffy splash animation (skip with `--no-anim`).
2. Checks `node` (`>= 22.19.0`), `npm`, `rg`, `fd`, and X11 clipboard tools.
3. Raises `ulimit -n` to `2048` if the current soft limit is below `1024`.
4. Runs `npm ci --ignore-scripts` (no untrusted package lifecycle scripts are executed).
5. Checks whether your OpenBSD `node` binary has native TypeScript stripping (`process.features.typescript`). If not, it automatically enables `./ts-loader.mjs` (powered by `@esbuild/openbsd-*`) for the build step.
6. Builds all workspace packages and produces the self-contained CLI bundle in `packages/coding-agent/dist/bundle/cli.js`.
7. Installs the executable launcher at `~/.local/bin/puffypi` and a convenience symlink `~/.local/bin/pi -> ~/.local/bin/puffypi`.

### Installer Options

```sh
./install-openbsd.sh --prefix /usr/local     # Install to /usr/local/bin/puffypi (may need doas for install)
./install-openbsd.sh --offline               # Build without refreshing remote model catalogs
./install-openbsd.sh --build-only            # Build the bundle without creating launchers
./install-openbsd.sh --no-anim               # Print static Puffy banner instead of animating
./install-openbsd.sh --no-pi-alias           # Install only `puffypi`, without the `pi` symlink
```

### 3. Add `~/.local/bin` to your `PATH`

OpenBSD's default login shell (`ksh`) reads `~/.profile`. Add `~/.local/bin` if it is not already present:

```sh
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.profile
. ~/.profile
```

### 4. Verify

```sh
puffypi --version
puffypi --help
```

---

## Manual Step-by-Step Build

If you prefer not to run the installer script, you can execute each step by hand:

```sh
cd puffypi
ulimit -n 2048

# 1. Install pinned dependencies without running lifecycle scripts
npm ci --ignore-scripts

# 2. Build all packages (use ts-loader.mjs if `node -p 'process.features.typescript'` prints false)
NODE_OPTIONS="--import $PWD/ts-loader.mjs" npm run build

# 3. Smoke-test the built CLI bundle (runs with bare node, no ts-loader needed)
node packages/coding-agent/dist/bundle/cli.js --version

# 4. Install launchers manually
mkdir -p "$HOME/.local/bin"
cat > "$HOME/.local/bin/puffypi" <<EOF
#!/bin/sh
exec node "$PWD/packages/coding-agent/dist/bundle/cli.js" "\$@"
EOF
chmod 755 "$HOME/.local/bin/puffypi"
ln -sf "$HOME/.local/bin/puffypi" "$HOME/.local/bin/pi"
```

---

## First Run, Login, and Usage

Start PuffyPi inside any project directory:

```sh
cd /path/to/your/project
puffypi
```

Or use the `pi` alias:

```sh
pi
```

Inside the interactive TUI:
- Run `/login` to authenticate with a supported provider subscription or configure an API key.
- Alternatively, export standard provider environment variables (`ANTHROPIC_API_KEY`, `OPENAI_API_KEY`, `GEMINI_API_KEY`, etc.) before launching `puffypi`.
- Click the **Puffy** logo in the top-left header to launch the 3D spinning Puffy animation (press any key or click again to dismiss).
- Configuration, sessions, extensions, and themes live in `~/.pi/` (identical to upstream Pi so existing extensions, skills, and themes work without changes).

Non-interactive / scripted mode:

```sh
puffypi -p "Summarize the git diff in this repository"
puffypi --mode json -p "List all TODO comments"
```

---

## Clipboard and Terminal Notes on OpenBSD

- **X11 desktop sessions (`DISPLAY` set):** install `xclip` (`doas pkg_add xclip`) for both text copy/paste and image paste, or `xsel` for text copy/paste.
- **Headless / SSH / console sessions (`DISPLAY` unset):** copy automatically falls back to terminal **OSC 52** escape sequences so copied text reaches your local terminal's clipboard.
- **Inside `tmux`:** enable OSC 52 passthrough in `~/.tmux.conf` if you want clipboard copies over SSH to reach your local desktop:
  ```tmux
  set -s set-clipboard on
  ```
- **Force OSC 52 over multiplexers:** set `PI_CLIPBOARD_OSC52=1` in your environment.
- **Shell tool (`/bin/sh` vs `bash`):** if GNU `bash` is installed (`doas pkg_add bash`), PuffyPi finds `/usr/local/bin/bash` on `PATH`. If not installed, it falls back cleanly to `/bin/sh`. You can also set an explicit `shellPath` (such as `/bin/ksh`) in `~/.pi/agent/settings.json`.

---

## Running Tests and Checks

- **Lint, type-check, and repository invariants:**
  ```sh
  NODE_OPTIONS="--import $PWD/ts-loader.mjs" npm run check
  ```
  `scripts/biome-check.mjs` automatically falls back to `@biomejs/wasm-nodejs` on OpenBSD, and `typescript` 7 ships a native OpenBSD compiler binary.
- **Pure Node tests (`packages/tui` and `scripts`):**
  ```sh
  node --test scripts/preview-packages.test.mjs
  (cd packages/tui && NODE_OPTIONS="--import $PWD/../../ts-loader.mjs" node --test test/*.test.ts)
  ```
- **Vitest suites (`packages/coding-agent`, `packages/durable`, `packages/chord`):**
  Vitest 4.1 depends on `vite` / `@rolldown/binding`, which currently does not publish a prebuilt OpenBSD native binary in npm. Building and running PuffyPi itself does not depend on `rolldown` (it uses `tsc` and `esbuild`, both of which have native OpenBSD binaries).

---

## Tracking Upstream pi.dev

To pull newer upstream releases from `earendil-works/pi` while keeping the OpenBSD patches and Puffy branding:

```sh
git remote add upstream https://github.com/earendil-works/pi.git
git fetch upstream
git rebase upstream/main
./install-openbsd.sh
```

---

## Troubleshooting

- **`EMFILE: too many open files` during `npm ci` or `npm run build`:**
  Raise `openfiles-cur` to at least `2048` in `/etc/login.conf` (and run `doas cap_mkdb /etc/login.conf`), or run `ulimit -n 2048` before building.
- **Out-of-memory / `FATAL ERROR: Reached heap limit` during build:**
  Increase `datasize-cur` in `/etc/login.conf` (at least `2048M`) for your login class.
- **`ripgrep not found` or `fd not found` warning at startup:**
  Install them from OpenBSD packages: `doas pkg_add ripgrep fd`.
- **`Clipboard unavailable: install xclip or xsel`:**
  Install `xclip` (`doas pkg_add xclip`) or verify `$DISPLAY` points to your active X11 server.
- **`ERR_UNKNOWN_FILE_EXTENSION` for `.ts` during manual build:**
  Your `node` binary was built `--without-amaro`. Run `npm run build` via `./install-openbsd.sh` or set `NODE_OPTIONS="--import $PWD/ts-loader.mjs"`.

---

## License

### PuffyPi OpenBSD Fork Additions and Modifications (ISC License)

```text
Copyright 2026 Pau Amaro Seoane

Permission to use, copy, modify, and/or distribute this software for any
purpose with or without fee is hereby granted, provided that the above
copyright notice and this permission notice appear in all copies.

THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES WITH
REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF MERCHANTABILITY AND
FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY SPECIAL, DIRECT,
INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES WHATSOEVER RESULTING FROM
LOSS OF USE, DATA OR PROFITS, WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR
OTHER TORTIOUS ACTION, ARISING OUT OF OR IN CONNECTION WITH THE USE OR
PERFORMANCE OF THIS SOFTWARE.
```

### Upstream Pi Codebase (MIT License)

PuffyPi is a fork of [earendil-works/pi](https://github.com/earendil-works/pi), which is licensed under the MIT License (`Copyright (c) 2026 Earendil Inc.`). See [LICENSE](LICENSE) for the full text of both licenses.
