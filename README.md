# aerial-wallpaper

Apple's Aerial screensaver footage, playing as your live GNOME desktop background, with a Conky system panel on top.
One video per monitor, hardware-decoded, paused when a window covers it.

![An Aerial video as the desktop background, the Conky panel at the right, a normal window above both](docs/screenshots/desktop.jpg)

GNOME Shell 51 on Wayland. The videos (about 45 GB of 4K footage) are downloaded from Apple, not shipped here.

## Features

- **Live video wallpaper.** Underwater, Space, Cities and Landscapes clips, shuffled. The video stays behind every
  window, on every workspace, and shows in the overview too.
- **Every monitor its own.** A separate video, playlist and panel on each monitor, or video only on some of them.
- **Fit and flip.** Show the whole picture with black bars, fill the screen and crop, or stretch; mirror it horizontally,
  vertically or both. Set globally or per monitor.
- **Stays out of the way.** Pauses while a fullscreen or maximized window covers a monitor or the screen is blanked,
  and stops while the session is locked. Decodes on the GPU, so it costs about 1% CPU.
- **Conky panel.** Clock, CPU, cores, memory, GPU, disks, network, processes and the name of the current clip, built from
  settings: pick sections, order, position, font, colours and opacity, or bring your own Conky config.
- **Three ways to configure.** A preferences window, a CLI for scripts, or `gsettings`. Every change applies immediately.

## Gallery

**Two monitors.** The 4K primary plays the default playlist with the full panel; the 1080p monitor plays the `Space`
category with just the clock and the current clip.

![Two monitors, each with its own video and panel](docs/screenshots/multimon-desktop.jpg)

**The panel, restyled from the CLI.** Moved to the bottom left, accent colour changed, processes section removed:

![The desktop after restyling the panel from the CLI](docs/screenshots/desktop-restyled.jpg)

<p>
<img src="docs/screenshots/conky-panel.jpg" alt="The full Conky panel" width="235">
&nbsp;
<img src="docs/screenshots/multimon-panel.jpg" alt="A minimal panel: clock and current clip" width="300">
</p>

## Install

Needs Fedora (or similar) with GNOME Shell 51 on Wayland, `mpv` and `conky`.

```sh
sudo dnf install mpv conky
git clone https://github.com/viablesys/aerial-wallpaper && cd aerial-wallpaper
glib-compile-schemas extension/schemas
ln -s "$PWD/extension" ~/.local/share/gnome-shell/extensions/aerial-wallpaper@viablesys
ln -sfn "$PWD/bin/wall-aerial" ~/.local/bin/wall-aerial
ln -sfn "$PWD/bin/aerial-wallpaper" ~/.local/bin/aerial-wallpaper
cp systemd/aerial-*@.service ~/.config/systemd/user/ && systemctl --user daemon-reload
bin/aerial-fetch                    # downloads the videos to ~/Videos/aerial (about 45 GB)
```

Log out and back in (Wayland only picks up new extensions at login), then:

```sh
gnome-extensions enable aerial-wallpaper@viablesys
aerial-wallpaper status
```

**Hardware decoding.** The clips are 4K HEVC. Fedora's own Mesa leaves HEVC decoding out, so on AMD graphics
each monitor's video would take about five CPU cores. Install RPM Fusion's driver and it drops to about 1%:

```sh
sudo dnf install mesa-va-drivers-freeworld
```

[aerial.md](aerial.md) covers the video library: downloading, checking, playlists and the skip list.

## Configure

Open the preferences from the Extensions app, or run `aerial-wallpaper prefs`.

| Wallpaper | Monitors | Command line |
|:---:|:---:|:---:|
| ![Wallpaper page: playlist, fit, flip, pause](docs/screenshots/prefs-wallpaper.png) | ![Monitors page: per-monitor video, playlist, fit, flip and panel](docs/screenshots/prefs-monitors.png) | ![CLI page: the equivalent commands](docs/screenshots/prefs-cli.png) |

| Conky | Widgets |
|:---:|:---:|
| ![Conky page: sections, position, font, colours](docs/screenshots/prefs-conky.png) | ![Widgets page: other windows to keep on the desktop](docs/screenshots/prefs-widgets.png) |

Everything in the window is also on the command line:

```sh
aerial-wallpaper set playlist Space               # a playlist or a category
aerial-wallpaper set video-fit fill               # fit | fill | stretch
aerial-wallpaper set video-flip horizontal        # none | horizontal | vertical | both
aerial-wallpaper next                             # skip to another clip
aerial-wallpaper monitors                         # what each monitor shows

aerial-wallpaper monitor HDMI-A-1 set playlist Space conky true conky-sections clock,aerial
aerial-wallpaper monitor DP-1 set video-fit fill video-flip horizontal

aerial-wallpaper set conky-enabled true
aerial-wallpaper set conky-position bottom-left
aerial-wallpaper conky disable processes
aerial-wallpaper keys                             # every setting, with allowed values
```

Reads take `--json`. With no per-monitor settings, only the primary monitor plays.

## How it works

The extension starts one `mpv` per monitor and one Conky per panel as systemd user units. Each window opens as an
ordinary Wayland window; the extension then turns it into a desktop-layer window on its monitor, hides it from
alt-tab, the dash and the overview, and controls `mpv` over its IPC socket. GNOME has no layer-shell, so this is how
a normal player and panel can live under every window. Flip is a GPU shader rather than an `mpv` filter, so it
doesn't turn hardware decoding off.

`bin/wall-aerial` also plays the videos fullscreen as a screensaver-style player outside the wallpaper.

## Development

[CLAUDE.md](CLAUDE.md) has the layout, settings model, runtime files and extension guide. Three headless tests run a
throwaway GNOME Shell (one or two virtual monitors) and touch nothing in your session:

```sh
tests/headless-test.sh     # playback, overview, pause under a maximized window
tests/conky-test.sh        # panel stacking, placement, live restyling, preferences screenshots
tests/multimon-test.sh     # two monitors: per-monitor players, panels, pause, fit/flip, Monitors page
```

The screenshots above come from these tests.
