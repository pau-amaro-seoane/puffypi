#!/bin/sh
# Build and install PuffyPi (OpenBSD-current fork of pi.dev) from source.
# Uses strictly POSIX sh syntax so it runs under OpenBSD's base /bin/sh and /bin/ksh.
#
# Usage:
#   ./install-openbsd.sh [--prefix DIR] [--build-only] [--offline] [--no-anim] [--no-pi-alias]
#
# Defaults:
#   --prefix "$HOME/.local"   Installs launcher at "$PREFIX/bin/puffypi" and symlink "$PREFIX/bin/pi"

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_DIR="${PI_REPO_DIR:-$SCRIPT_DIR}"
TS_LOADER="$REPO_DIR/ts-loader.mjs"
PREFIX="${PREFIX:-$HOME/.local}"
BUILD_ONLY=0
OFFLINE=0
NO_ANIM=0
NO_PI_ALIAS=0

while [ $# -gt 0 ]; do
	case "$1" in
		--prefix)
			if [ $# -lt 2 ]; then
				printf 'error: --prefix requires a directory argument\n' >&2
				exit 1
			fi
			PREFIX=$2
			shift 2
			;;
		--build-only)
			BUILD_ONLY=1
			shift
			;;
		--offline)
			OFFLINE=1
			shift
			;;
		--no-anim)
			NO_ANIM=1
			shift
			;;
		--no-pi-alias)
			NO_PI_ALIAS=1
			shift
			;;
		-h|--help)
			sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
			exit 0
			;;
		*)
			printf 'error: unknown option: %s\n' "$1" >&2
			exit 1
			;;
	esac
done

ESC=$(printf '\033')
RST="${ESC}[0m"
BOLD="${ESC}[1m"
DIM="${ESC}[2m"
GOLD="${ESC}[38;5;220m"
SPIKE="${ESC}[38;5;214m"
BLUE="${ESC}[38;5;74m"
CYAN="${ESC}[38;5;117m"
WHITE="${ESC}[97m"

pause_frame() {
	sleep "$1" 2>/dev/null || true
}

print_static_puffy() {
	printf '\n'
	printf '  %s        \\ | /        %s   %s°%s\n' "$SPIKE" "$RST" "$CYAN" "$RST"
	printf '  %s      --%s.---.%s--      %s  %so%s\n' "$SPIKE" "$GOLD" "$SPIKE" "$RST" "$CYAN" "$RST"
	printf '  %s  ><%s / %s(o) (o)%s \\ %s-   %s\n' "$BLUE" "$GOLD" "$WHITE" "$GOLD" "$SPIKE" "$RST"
	printf '  %s  ><%s(    ^    )%s==    %s\n' "$BLUE" "$GOLD" "$SPIKE" "$RST"
	printf '  %s      --%s'\''---'\''%s--      %s\n' "$SPIKE" "$GOLD" "$SPIKE" "$RST"
	printf '  %s        / | \\        %s\n' "$SPIKE" "$RST"
	printf '\n'
	printf '  %s%sPuffy%s%sPi%s  %sOpenBSD-current fork of pi.dev%s\n\n' "$BOLD" "$GOLD" "$BLUE" "$BOLD" "$RST" "$DIM" "$RST"
}

draw_puffy_frame() {
	stage=$1
	eye=$2
	bubble=$3
	pad=$4

	printf '%s[H' "$ESC"
	printf '\n'
	case "$stage" in
		swim)
			printf '%s                  %s%s%s\n' "$pad" "$CYAN" "$bubble" "$RST"
			printf '%s     %s .---.%s       \n' "$pad" "$GOLD" "$RST"
			printf '%s  %s><%s(%s  %s  %s)%s>     \n' "$pad" "$BLUE" "$GOLD" "$WHITE" "$eye" "$GOLD" "$SPIKE" "$RST"
			printf '%s     %s '\''---'\''%s       \n' "$pad" "$GOLD" "$RST"
			printf '                                        \n'
			printf '                                        \n'
			;;
		puff1)
			printf '%s       %s\\ | /%s     %s%s%s\n' "$pad" "$SPIKE" "$RST" "$CYAN" "$bubble" "$RST"
			printf '%s     %s-%s.-----.%s-    \n' "$pad" "$SPIKE" "$GOLD" "$SPIKE" "$RST"
			printf '%s  %s><%s / %s%s%s \\ %s-  \n' "$pad" "$BLUE" "$GOLD" "$WHITE" "$eye" "$GOLD" "$SPIKE" "$RST"
			printf '%s  %s><%s(   ^   )%s-    \n' "$pad" "$BLUE" "$GOLD" "$SPIKE" "$RST"
			printf '%s     %s-%s'\''-----'\''%s-    \n' "$pad" "$SPIKE" "$GOLD" "$SPIKE" "$RST"
			printf '%s       %s/ | \\%s      \n' "$pad" "$SPIKE" "$RST"
			;;
		puff2)
			printf '%s       %s\\ | /%s      %s%s%s\n' "$pad" "$SPIKE" "$RST" "$CYAN" "$bubble" "$RST"
			printf '%s     %s--%s.---.%s--    \n' "$pad" "$SPIKE" "$GOLD" "$SPIKE" "$RST"
			printf '%s  %s><%s / %s%s%s \\ %s- \n' "$pad" "$BLUE" "$GOLD" "$WHITE" "$eye" "$GOLD" "$SPIKE" "$RST"
			printf '%s  %s><%s(    ^    )%s== \n' "$pad" "$BLUE" "$GOLD" "$SPIKE" "$RST"
			printf '%s     %s--%s'\''---'\''%s--    \n' "$pad" "$SPIKE" "$GOLD" "$SPIKE" "$RST"
			printf '%s       %s/ | \\%s      \n' "$pad" "$SPIKE" "$RST"
			;;
	esac
	printf '\n'
	printf '  %s%sPuffy%s%sPi%s  %sOpenBSD-current fork of pi.dev%s\n' "$BOLD" "$GOLD" "$BLUE" "$BOLD" "$RST" "$DIM" "$RST"
}

puffy_logo_animation() {
	if [ "$NO_ANIM" -eq 1 ] || [ ! -t 1 ] || [ "${TERM:-}" = "dumb" ]; then
		print_static_puffy
		return
	fi

	hide="${ESC}[?25l"
	show="${ESC}[?25h"

	trap 'printf "%s%s\n" "$RST" "$show"; trap - INT TERM; exit 130' INT TERM
	printf '%s%s[2J%s[H' "$hide" "$ESC" "$ESC"

	draw_puffy_frame swim "o" "." "  "
	pause_frame 0.09
	draw_puffy_frame swim "o" "o" "    "
	pause_frame 0.09
	draw_puffy_frame swim "o" "O" "      "
	pause_frame 0.09
	draw_puffy_frame puff1 "(o) (o)" "o" "    "
	pause_frame 0.11
	draw_puffy_frame puff2 "(o) (o)" "O" "  "
	pause_frame 0.16
	draw_puffy_frame puff2 "(-) (-)" "°" "  "
	pause_frame 0.10
	draw_puffy_frame puff2 "(o) (o)" "o" "  "
	pause_frame 0.16
	draw_puffy_frame puff2 "(O) (O)" "O" "  "
	pause_frame 0.12
	draw_puffy_frame puff2 "(o) (o)" "°" "  "
	pause_frame 0.25

	printf '%s%s\n' "$RST" "$show"
	trap - INT TERM
}

check_cmd() {
	command -v "$1" >/dev/null 2>&1
}

puffy_logo_animation

if ! check_cmd node || ! check_cmd npm; then
	printf 'error: node and npm are required. On OpenBSD run:\n  doas pkg_add node\n' >&2
	exit 1
fi

NODE_VER=$(node -p 'process.versions.node')
NODE_MAJOR=$(printf '%s' "$NODE_VER" | cut -d. -f1)
NODE_MINOR=$(printf '%s' "$NODE_VER" | cut -d. -f2)
if [ "$NODE_MAJOR" -lt 22 ] || { [ "$NODE_MAJOR" -eq 22 ] && [ "$NODE_MINOR" -lt 19 ]; }; then
	printf 'error: PuffyPi requires Node.js >= 22.19.0 (found %s)\n' "$NODE_VER" >&2
	exit 1
fi

if [ ! -d "$REPO_DIR/packages/coding-agent" ]; then
	printf 'error: PuffyPi repository not found at %s\n' "$REPO_DIR" >&2
	exit 1
fi

# Warn about recommended OpenBSD runtime packages.
MISSING_PKGS=""
check_cmd rg || MISSING_PKGS="$MISSING_PKGS ripgrep"
check_cmd fd || MISSING_PKGS="$MISSING_PKGS fd"
if [ -n "$MISSING_PKGS" ]; then
	printf 'warning: missing recommended tools:%s\n' "$MISSING_PKGS" >&2
	printf '  Install on OpenBSD with: doas pkg_add%s\n' "$MISSING_PKGS" >&2
fi
if [ -n "${DISPLAY:-}" ] && ! check_cmd xclip && ! check_cmd xsel; then
	printf 'note: X11 detected without xclip/xsel. For clipboard support run:\n  doas pkg_add xclip\n' >&2
fi

# Check open-file limit; OpenBSD defaults (often 512) can be tight during npm/tsc builds.
NOFILE=$(ulimit -n 2>/dev/null || printf '0')
case "$NOFILE" in
	''|*[!0-9]*) ;;
	*)
		if [ "$NOFILE" -gt 0 ] && [ "$NOFILE" -lt 1024 ]; then
			ulimit -n 2048 2>/dev/null || printf 'warning: open files limit is %s; consider raising openfiles in /etc/login.conf\n' "$NOFILE" >&2
		fi
		;;
esac

cd "$REPO_DIR"

printf 'Installing dependencies (npm ci --ignore-scripts)...\n'
npm ci --ignore-scripts

# Distro Node builds compiled --without-amaro lack native TypeScript stripping.
HAS_TS=$(node -p 'Boolean(process.features && process.features.typescript)')
BUILD_NODE_OPTIONS="${NODE_OPTIONS:-}"
if [ "$HAS_TS" != "true" ]; then
	if [ ! -f "$TS_LOADER" ]; then
		printf 'error: Node lacks native TS stripping and %s is missing\n' "$TS_LOADER" >&2
		exit 1
	fi
	printf 'Node %s lacks native TS stripping; enabling esbuild loader for build.\n' "$NODE_VER"
	if [ -n "$BUILD_NODE_OPTIONS" ]; then
		BUILD_NODE_OPTIONS="$BUILD_NODE_OPTIONS --import $TS_LOADER"
	else
		BUILD_NODE_OPTIONS="--import $TS_LOADER"
	fi
fi

if [ "$OFFLINE" -eq 1 ]; then
	printf 'Building PuffyPi packages (offline)...\n'
	NODE_OPTIONS="$BUILD_NODE_OPTIONS" npm run build:offline
else
	printf 'Building PuffyPi packages...\n'
	NODE_OPTIONS="$BUILD_NODE_OPTIONS" npm run build
fi

CLI_JS="$REPO_DIR/packages/coding-agent/dist/bundle/cli.js"
if [ ! -f "$CLI_JS" ]; then
	printf 'error: expected bundle not found at %s\n' "$CLI_JS" >&2
	exit 1
fi

PI_VERSION=$(node "$CLI_JS" --version)
printf 'Built PuffyPi %s successfully.\n' "$PI_VERSION"

if [ "$BUILD_ONLY" -eq 1 ]; then
	exit 0
fi

BIN_DIR="$PREFIX/bin"
mkdir -p "$BIN_DIR"
LAUNCHER="$BIN_DIR/puffypi"

cat >"$LAUNCHER" <<EOF
#!/bin/sh
exec node "$CLI_JS" "\$@"
EOF
chmod 755 "$LAUNCHER"

printf 'Installed launcher at %s\n' "$LAUNCHER"

if [ "$NO_PI_ALIAS" -eq 0 ]; then
	ln -sf "$LAUNCHER" "$BIN_DIR/pi"
	printf 'Installed symlink at %s -> %s\n' "$BIN_DIR/pi" "$LAUNCHER"
fi

case ":$PATH:" in
	*":$BIN_DIR:"*) ;;
	*)
		printf 'Add %s to PATH (for example in ~/.profile):\n  export PATH="%s:$PATH"\n' "$BIN_DIR" "$BIN_DIR"
		;;
esac
printf 'Verify with: %s --version\n' "$LAUNCHER"
