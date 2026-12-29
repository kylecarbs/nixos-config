# nixos-config

This repository holds the NixOS configuration for my computers.

Feel free to use it as a reference!

The laptop enables [Pods](https://github.com/superultrainc/pods) for AirPods
controls, battery levels, ear detection, and a PipeWire microphone. Apply with
`make laptop`; the `podsd` user service starts with the graphical session and
shows its controls in the Waybar tray. BlueZ experimental advertisement monitoring
enables nearby case battery readings and auto connect after the AirPods have
connected once with Pods running. Check the service with
`systemctl --user status podsd` and inspect the AirPods with `pods status`.
Pods uses its upstream Rust toolchain pin; update it with
`nix flake update pods rust-overlay`.

The laptop uses Waybar with the previous swaybar's 22-pixel height, Fira Code 9,
workspace colors, and PR, battery, disk, CPU, memory, and clock layout. The PR
count keeps its right-click shortcut to review requests. Sway launches the bar
directly, so it does not need a separate Waybar systemd service. The desktop
retains swaybar and py3status; `kyle.gui.bar` selects the bar per host.

The laptop's speaker icon opens [PWVuControl](https://github.com/saivert/pwvucontrol)
for playback, microphone, device, and per-application audio controls. Scroll over
the icon to change output volume, or right-click to toggle mute. PWVuControl is
also available in the app launcher.

The laptop and desktop enable CUPS and Avahi to discover network printers,
including driverless IPP/AirPrint printers. Apply the configuration with
`make laptop` or `make desktop`, then reopen Chrome and select the printer under
**Print → Destination → See more**. If a printer needs to be added manually,
use the CUPS interface at <http://localhost:631>.

`hosts/server.nix` publishes private Tailscale Services with per-service systemd
units. Polydex forwards TCP ports 8123 and 9000 to ClickHouse on localhost.
With Tailscale 1.98.5, `set-config --service=svc:<name>` takes a per-service JSON
file with top-level `version` and `endpoints`; the `--all` format instead wraps
named services in `services`. Advertising a service alone does not load its
endpoint mappings. The publisher units restart with `tailscaled` to reapply them.
Verify the loaded mappings with `sudo tailscale serve get-config --service=svc:polydex`.

The laptop and server accept remote SSH only over Tailscale (`tailscale0`).
The server requires a key for `kyle` and disables root SSH login.
Its public interface, `eno1`, accepts no new inbound
connections, including forwarded traffic to Docker containers on any protocol,
so a container port published on `0.0.0.0` is still unreachable from the
internet. tailscaled accepts all traffic on `tailscale0` before the NixOS
firewall runs, so Tailscale ACLs decide which peers reach which ports. If
Tailscale is down, use the hosting provider's console or rescue system to get in.

The `laptop-amd64` configuration allows AirPlay discovery (UDP 5353) and sender
timing/audio replies (UDP 60000–60010) on its Wi-Fi interface, `wlp0s20f3`.
These match the default ports used by the `airplay-linux` CLI. The rules take
effect after applying the configuration; temporary manual firewall rules are
replaced when the firewall restarts or the machine reboots.

The server and desktop use the 6.18 LTS kernel and the laptop uses the latest
stable kernel from a separate `nixpkgs-kernel` input, so kernel security updates
do not require updating the other system packages. The laptop requires Linux
7.3.4 or newer, which includes the NoisyTCP and CVS shared-GPIO fixes. Its kernel
can come from Nix's binary cache; the PSys camera module keeps its separate ABI
patch without forcing a full kernel compilation.
To update and stage a kernel for the next reboot:

```sh
nix flake update nixpkgs-kernel
sudo nixos-rebuild boot --flake .#server-amd64
```

Use `desktop-amd64` or `laptop-amd64` for the other hosts.

Reboot when ready, then check `uname -r` to verify the new kernel is running.
After rebuilding and rebooting, verify that the booted kernel matches the
staged generation:

```sh
readlink -f /run/booted-system/kernel /nix/var/nix/profiles/system/kernel
```

Both paths should resolve to the same patched kernel in the Nix store.
Staging a kernel does not patch the currently running kernel. For
CVE-2026-98432, the 6.18 branch requires version 6.18.56 or newer. For
[NoisyTCP (CVE-2026-99288)](https://github.com/V4bel/NoisyTCP), it requires
6.18.63 or newer. The kernel fix covers host and container networking.
Do not disable SYN cookies as a permanent workaround: that reduces SYN-flood
protection and would need to be applied separately to every network namespace.
