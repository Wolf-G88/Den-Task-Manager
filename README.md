<img src="art/logo-large.png" width="480" alt="Den Task Manager logo">

# Den Task Manager

A small, fast task manager for Linux, written in Zig. It shows what your computer
is doing and lets you end, suspend or reprioritize programs, and you can make it
look the way you want.

- **One static program.** No Qt or GTK, no background service, no indexer, no telemetry.
- **Light.** Made to stay under 8 MB of memory and close to 0% CPU. See the measurements below.
- **Processes, applications and services** in lists you can search and sort.
- **A bar for every CPU core**, memory bars, and disk and network graphs.
- **Disks and temperatures**, in Celsius or Fahrenheit.
- **Your own look.** Colors, font, icons and background scene, one by one or together as a skin.
- **Wayland and X11**, Debian-based systems first.

## Measurements

Design target: under 8 MB of memory. Measured on Linux (Ubuntu 24.04 in a 4-core
virtual machine, about 900 processes running, refreshing every 2 seconds,
version 0.1.0):

| | Memory (RSS) | CPU, whole machine |
| --- | --- | --- |
| Wayland, 1180x780 | 2.7 MB | 0.16% |
| X11, 1180x780, every page opened once | 2.7 MB | 0.18% |
| X11, 3840x2160 | 3.4 MB | 0.45% |
| Performance page | 2.7 MB | 0.06% |

Version 0.1.2 measured 2.4 MB on Wayland with about 12 processes running, and
3.3 MB on the About page, which shows the logo large. The first frame is on screen about 25 ms after the start. The window's own pixels
are held by the desktop, as for every program, and are not in these figures. The About page shows the live reading on your computer.

## Install

Debian, Ubuntu and Kubuntu: add the repository once, then install and update
in Discover or with apt.

```sh
sudo mkdir -p /etc/apt/keyrings
sudo wget -O /etc/apt/keyrings/den-task-manager.gpg https://wolf-g88.github.io/Den-Task-Manager/den-task-manager.gpg
sudo wget -O /etc/apt/sources.list.d/den-task-manager.sources https://wolf-g88.github.io/Den-Task-Manager/den-task-manager.sources
sudo apt update
sudo apt install den-task-manager
```

Other ways, from [Releases](https://github.com/Wolf-G88/Den-Task-Manager/releases):

- A downloaded package: `sudo apt install ./den-task-manager_0.1.2_amd64.deb`
- Anywhere else: unpack the archive and run `./install.sh`, or just run `./den-task-manager`

To build it yourself, see [Building](#building).

It speaks Wayland and X11 directly and picks the one the desktop uses.
`DEN_DISPLAY=x11` forces X11.

## What is where

| Page | Shows |
| --- | --- |
| Processes | name, PID, CPU, memory, disk read and write, network, user, threads |
| Performance | a bar per core, memory bars, disk and network graphs |
| Applications | open applications with all their processes added up |
| Services | systemd services, yours and the system's: start, stop, restart |
| Resources | OS, kernel, uptime, CPU, RAM, disks, temperatures |
| Settings | colors, font, icons, scene, skins, refresh rate, Celsius or Fahrenheit |
| About | version, and the program's own live memory and CPU use |

### Keys

| Keys | Action |
| --- | --- |
| Ctrl+Shift+Esc or Ctrl+Alt+Esc | open Den Task Manager from anywhere (KDE Plasma) |
| just type, or Ctrl+F | search |
| Delete, Shift+Delete | end, force end |
| Enter or double click | show the program's file in Den Penthouse, a companion Wolf Tech app |
| right click | suspend, resume, priority and the rest |
| F5, Ctrl+1 to 7, Ctrl+Q | refresh, pages, quit |

Plasma itself listens for these two shortcuts, so nothing of Den Task Manager runs
until you press one. If something else already has one of them, Plasma leaves it
there. Change them in System Settings, Keyboard, Shortcuts. On other desktops,
add a shortcut for the command `den-task-manager`. Starting it while it is open
brings the open window to the front.

### What the numbers mean

CPU is the share of the whole machine. Memory is what the kernel calls resident
size (RES in top). Network per process counts TCP, because Linux keeps no such
counter for UDP. Disk and network of other users' processes are private to them
and show as a dash. Ending or changing those asks for the administrator
password through pkexec.

## Settings

`~/.config/den-task-manager/den-task-manager.conf`, plain text. Put an empty
`den-task-manager.conf` next to the program to keep settings there instead.

Colors, font, icons and scene are separate choices. Put your own beside the
settings file:

- `colors/NAME.conf`: lines like `accent = #5bbcff`
- `icons/NAME/`: PNG files named pulse, bars, grid, gear, chip, sliders, info, search, stop, pause, play, refresh, flag, start, app, term, close, max, min, check
- `scenes/`: PNG or JPEG pictures

### Skins

A skin is a folder in `skins/` with a `skin.conf`. Everything but the file
itself is optional:

```
name = Ember
author = You
background = #1a1210
accent = #ffb050
font = MyFont.ttf
icons = icons
scene = dusk.png
```

Color names: background, panel, raised, line, text, dim, accent, selected,
danger, icon, cpu, memory, disk, network, good.

A skin is checked before it is used: every line must be known, colors valid,
text readable, pictures and font sound, and nothing may point outside the
folder. One that fails is not applied and Settings says why.
`den-task-manager --check-skin FOLDER` does the same check.

## Building

Zig 0.15.2. `zig build --release=safe`, `zig build test`, and `pkg/make.sh` for
the packages. To change the logo, replace `art/logo.png` and run `pkg/icons.sh`.
`pkg/repo.sh` updates the APT repository, which lives in the
`gh-pages` branch. `vendor/` holds the public domain stb
headers.

## Status

Version 0.1.2 has everything described here. The built-in scene picture is still
a placeholder.

## License

MIT, see `LICENSE`. Made by Wolf Tech.
