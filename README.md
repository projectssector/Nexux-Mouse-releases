# Nexux Mouse

One mouse and keyboard across Windows and Linux PCs on the same Wi-Fi or LAN, with shared text copy and paste.

## Windows
Download `NexuxMouse-Setup-x.y.z.exe` from the [latest release](https://github.com/projectssector/Nexux-Mouse-releases/releases/latest) and run it.
The setup is not code-signed, so SmartScreen may warn: More info > Run anyway.
Update: run the newer setup. Uninstall: Settings > Apps > Nexux Mouse.

Or from PowerShell:

```powershell
# install, and update later (same command)
irm https://raw.githubusercontent.com/projectssector/Nexux-Mouse-releases/main/install.ps1 | iex

# uninstall
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/projectssector/Nexux-Mouse-releases/main/install.ps1))) -Uninstall
```

**Admin windows, UAC prompts and the lock screen** work with "Start with Windows" ticked in the setup (the default).
Pairing and settings need an administrator: press "Unlock" in the window. The paired PC is effectively an administrator of this one, so pair only PCs you control. Ctrl+Alt+Del is not sent.

**LAN cable:** two PCs joined by a cable connect by themselves, without pairing. Any PC running Nexux Mouse on that cable is trusted like a paired PC, so it is effectively an administrator of this one.

## Linux (x86_64)

Built for X11. On Wayland (the Ubuntu default) it runs through XWayland: controlling the Linux PC from the other one works best; its own mouse and keyboard may not cross over native Wayland windows.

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
