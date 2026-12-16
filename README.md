# Nexux Mouse

One mouse and keyboard across Windows and Linux PCs on the same Wi-Fi or LAN, with shared text copy and paste.

## Windows
Download `NexuxMouse-Setup-x.y.z.exe` from the [latest release](https://github.com/projectssector/Nexux-Mouse-releases/releases/latest) and run it.
The setup is not code-signed, so SmartScreen may warn: More info > Run anyway.
Update: run the newer setup. Uninstall: Settings > Apps > Nexux Mouse.

## Linux (x86_64, X11/Xorg session, not Wayland)

Ubuntu 25.10 and newer have no Xorg session for GNOME. Install an X11 desktop first (e.g. `sudo apt install xfce4`) and pick it on the login screen.

Install, and update later (same command):

```sh
curl -fsSL https://raw.githubusercontent.com/projectssector/Nexux-Mouse-releases/main/install.sh | sudo sh
```

Uninstall:

```sh
curl -fsSL https://raw.githubusercontent.com/projectssector/Nexux-Mouse-releases/main/install.sh | sudo sh -s -- --uninstall
```

## First run
1. Start it on both PCs (same version on each).
2. Pair them once: "Show my code" on one, "Find a PC" on the other, check both show the same number, press "Yes, they match" on each. They then connect by themselves: over the network cable when it is plugged in, over Wi-Fi otherwise.
3. Under "Screens", drag the other PC's screens to where it really sits.
4. Push the mouse through the edge where they touch. Ctrl+Alt+Esc brings it back.
