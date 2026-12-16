#!/bin/sh
# Nexux Mouse for Linux (x86_64, X11 session): Ubuntu, Mint, Kali, Debian, Arch, Fedora.
# DESTDIR=dir and NEXUX_TARBALL=file install a local build into a test folder (no root, no packages).
set -eu

URL=https://github.com/projectssector/Nexux-Mouse-releases/releases/latest/download/nexux-mouse-linux-x64.tar.gz
ROOT=${DESTDIR:-}
APP=$ROOT/opt/nexux-mouse
BIN=$ROOT/usr/local/bin/nexux-mouse
MENU=$ROOT/usr/share/applications/nexux-mouse.desktop
AUTOSTART=$ROOT/etc/xdg/autostart/nexux-mouse.desktop
ICON=$ROOT/usr/share/pixmaps/nexux-mouse.png
LAN="192.168.0.0/16 10.0.0.0/8 172.16.0.0/12"

die() { echo "nexux: $*" >&2; exit 1; }

# stdin is the script itself when piped into sh, so package managers must not read it
deps() {
    if command -v apt-get >/dev/null; then
        apt-get update </dev/null || true
        apt-get install -y libnotify-bin libx11-6 libxtst6 libxrandr2 libice6 libsm6 libfontconfig1 fontconfig fonts-dejavu-core </dev/null
    elif command -v pacman >/dev/null; then
        pacman -S --needed --noconfirm libnotify libx11 libxtst libxrandr libice libsm fontconfig ttf-dejavu </dev/null ||
            die "pacman failed. Update the system first (sudo pacman -Syu), then run this again."
    elif command -v dnf >/dev/null; then
        dnf install -y libnotify libX11 libXtst libXrandr libICE libSM fontconfig dejavu-sans-fonts </dev/null
    else
        echo "nexux: unknown package manager. Install libX11, libXtst, libICE, libSM and fontconfig yourself."
    fi
}

# opens (allow) or closes (delete allow) the two ports to private networks only
firewall() {
    [ -z "$ROOT" ] || return 0
    if command -v ufw >/dev/null && ufw status 2>/dev/null | grep -q "Status: active"; then
        for net in $LAN; do
            # shellcheck disable=SC2086
            ufw $1 from "$net" to any port 24900 proto tcp >/dev/null || true
            ufw $1 from "$net" to any port 24901 proto udp >/dev/null || true
        done
    elif command -v firewall-cmd >/dev/null && firewall-cmd --state >/dev/null 2>&1; then
        op=--add-port
        [ "$1" = allow ] || op=--remove-port
        firewall-cmd --permanent $op=24900/tcp $op=24901/udp >/dev/null && firewall-cmd --reload >/dev/null || true
    fi
}

stop() {
    for p in $(pgrep -x nexux-mouse 2>/dev/null); do
        case "$(readlink "/proc/$p/exe" 2>/dev/null)" in "$APP/nexux-mouse"*) kill "$p" 2>/dev/null || true ;; esac
    done
}

# everything runs from main, so a half-downloaded script does nothing
main() {
    [ -n "$ROOT" ] || [ "$(id -u)" = 0 ] || die "run with sudo"

    if [ "${1:-}" = --uninstall ]; then
        stop
        firewall "delete allow"
        rm -rf "$APP"
        rm -f "$BIN" "$MENU" "$AUTOSTART" "$ICON"
        echo "Removed. Your pairing code and settings are still in ~/.config/NexuxMouse."
        return
    fi

    [ "$(uname -m)" = x86_64 ] || die "only x86_64 is built so far (this is $(uname -m))"
    [ -n "$ROOT" ] || deps

    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    if [ -n "${NEXUX_TARBALL:-}" ]; then
        cp "$NEXUX_TARBALL" "$tmp/app.tar.gz"
    elif command -v curl >/dev/null; then
        curl -fsSL "$URL" -o "$tmp/app.tar.gz" || die "download failed: $URL"
    else
        wget -qO "$tmp/app.tar.gz" "$URL" || die "download failed: $URL"
    fi
    tar -xzf "$tmp/app.tar.gz" -C "$tmp"

    old=""
    [ ! -x "$APP/nexux-mouse" ] || old=$("$APP/nexux-mouse" --version 2>/dev/null || echo "an older version")
    stop # only now, with the download in hand
    install -Dm755 "$tmp/nexux-mouse" "$APP/nexux-mouse"
    install -Dm644 "$tmp/nexux-mouse.png" "$ICON"
    mkdir -p "$(dirname "$BIN")" "$(dirname "$MENU")" "$(dirname "$AUTOSTART")"
    ln -sfn /opt/nexux-mouse/nexux-mouse "$BIN"
    cat >"$MENU" <<EOF
[Desktop Entry]
Type=Application
Name=Nexux Mouse
Comment=Share mouse, keyboard and clipboard between PCs
Exec=/opt/nexux-mouse/nexux-mouse
Icon=nexux-mouse
Terminal=false
Categories=Utility;
EOF
    sed 's|^Exec=.*|& --tray|' "$MENU" >"$AUTOSTART"
    firewall allow
    if [ -n "$old" ]; then
        echo "Updated from $old to $("$APP/nexux-mouse" --version). Settings are kept. Start Nexux Mouse again from the app menu."
    else
        echo "Installed. Start it from your app menu or run: nexux-mouse (it also starts at every sign-in)."
    fi
    [ "${XDG_SESSION_TYPE:-}" != wayland ] || echo "nexux: you are on Wayland, where the app does not run yet. Log out and pick an X11 (Xorg) session."
    [ "${XDG_SESSION_TYPE:-}" != wayland ] || echo "nexux: Ubuntu 25.10+ has none for GNOME. Install one first, for example: sudo apt install xfce4"
}

main "$@"
