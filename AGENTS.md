This repository contains NixOS configurations for Kyle's machines.

System assumptions:

- Hosts run NixOS.
- For missing tools, prefer `nix-shell -p <package> --command '<command>'`.
- Interactive shells are Fish, though agent commands may run under Bash.

Project structure:

- `hosts/base.nix` is shared by every NixOS host and must stay usable by headless servers. It owns shared system defaults, TCP tuning, and the shared Home Manager user environment.
- `hosts/gui.nix` imports `hosts/base.nix` and adds Sway, desktop apps, GUI theming, status bar, screenshot tooling, and GUI-only Home Manager settings.
- `hosts/server.nix` imports `hosts/base.nix` and adds server-only SSH hardening, firewall, and service publishing config.
- `hardware/*.nix` files contain host hardware details. Role composition and role-specific host overrides happen explicitly in `flake.nix`.
- `hosts/config/AGENTS.md` is installed onto actual hosts as user-level agent guidance. Keep repository architecture notes in this root file instead.

GUI status bars:

- `kyle.gui.bar` defaults to swaybar; the laptop selects Waybar and the desktop retains swaybar with py3status. Keep the bar choice host-specific.
- Sway owns Waybar through `swaybar_command`; do not also enable its systemd service. Preserve the 22-pixel laptop bar, Fira Code 9, workspace colors, status order, and PR review shortcut when changing its appearance.
- `bin/waybar_status.py` preserves i3status's one-decimal disk and classical memory percentages; memory warnings still use available memory.

Server network exposure:

- The server's public interface (`eno1`) accepts no new inbound connections. An explicit `nixos-fw` rule drops new TCP on `eno1` even if a global port is opened, SSH is allowed only on `tailscale0`, and `DOCKER-USER` drops all new forwarded traffic from `eno1` for every protocol. tailscaled's `ts-input` chain accepts all `tailscale0` traffic first, so tailnet exposure is governed by Tailscale ACLs, not the NixOS firewall. Publish services through Tailscale or a Cloudflare tunnel rather than opening public ports, and ask before adding any public exception.
- Removing a rule from `networking.firewall.extraCommands` does not delete the live rule from Docker's `DOCKER-USER` chain. Delete stale rules by hand or reboot.

Kernel security updates:

- The server and desktop use `nixpkgs-kernel` for their 6.18 LTS kernel. Update that input independently of application packages and keep it at 6.18.63 or newer for NoisyTCP (CVE-2026-99288).
- The laptop uses `linuxPackages_latest` from `nixpkgs-kernel`, with a minimum kernel version of 7.3.4 for NoisyTCP. Prefer an unmodified kernel from the binary cache over a local kernel backport that forces a full compile; keep the PSys ABI patch on the separate camera module.
- Building or staging a kernel does not fix the running kernel; verify the booted version after reboot. Backports keep the version number, so also compare the booted kernel store path against the staged generation. A patched host kernel also protects its containers.

Laptop display:

- Keep the Dell laptop's internal display at 120 Hz. Restore Intel `xe` power-saving defaults one feature at a time after verifying boot, suspend/resume, and external displays. The base configuration retains the working overrides during validation; the `display-fbc` specialisation tests only frame-buffer compression.
- Display power-management kernel parameters require a reboot to take effect; rebuilding alone does not change the running driver.

Apple keyboards:

- Keep keyboard fixes specific to the affected model. The USB Magic Keyboard with Numeric Keypad (`05ac:026c`) uses an hwdb mapping from left Ctrl to right Ctrl to bypass the global `hid_apple.swap_fn_leftctrl=1` setting; preserve that setting for compact keyboards. Trigger udev for the affected keyboard or reconnect it after applying hwdb changes.

Camera validation:

- Keep image processing and sensor tuning in the shared camera producer so every application receives the same processed image. The IPU7 laptop uses Intel's hardware ISP through the NixOS IPU7 module and V4L2 relay; prevent libcamera from competing for its raw sensor.
- Test exposure recovery after lighting changes and compare 720p/1080p output after auto-exposure settles. A successful stream alone does not establish image quality. Verify the shared PipeWire path as well as the processed V4L2 camera.
- After camera stack updates, verify microphone capture and relay restart discovery too: this Dell's CVS bridge shares an audio GPIO, and the loopback device only advertises capture after its producer starts.
- Linux 7.3.4 includes the CVS wake IRQ fix for the shared audio GPIO. Use the in-tree CVS driver rather than restoring the obsolete out-of-tree replacement.
- Keep the out-of-tree PSys module's shared structures compatible with the in-tree IPU7 core. Vendor-only fields in `ipu7_bus_device` caused an out-of-bounds write and a boot hang in `cvs_core_probe`; the PSys ABI patch keeps its mutex private and removes the unsupported callback. A working stream alone does not rule out this memory corruption.
- `fetchpatch` hashes cover normalized patches, not raw Patchwork mbox downloads. Inspect the patch content before correcting a hash mismatch.

Agent behavior:

- Ask for direction when a decision would otherwise require an implicit assumption.
- After making changes, clean up old or legacy code and documentation that the change makes obsolete.
