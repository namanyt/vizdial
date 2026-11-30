<p align="center">
  <img src="data/vizdial.png" alt="Vizdial logo" width="128" />
</p>

<h1 align="center">Vizdial</h1>

<p align="center">
  A frosted, 120 FPS OpenGL radial audio visualizer with a 5-zone logarithmic dual-window FFTW3F engine and PipeWire/PulseAudio monitor capture.
</p>

<p align="center">
  <img src="assets/demo.gif" alt="Vizdial live demo over blurred desktop" width="540" />
</p>

## Screenshots

<table>
  <tr>
    <td align="center">
      <img src="assets/preview.png" alt="Vizdial auto KDE and Matugen theme" width="420" /><br />
      <sub><b>Auto Theme</b> (KDE Accent / Matugen + KWin frosted blur)</sub>
    </td>
    <td align="center">
      <img src="assets/monochrome.png" alt="Vizdial monochrome palette" width="420" /><br />
      <sub><b>Monochrome</b> (<code>--monochrome</code> / key <code>C</code>)</sub>
    </td>
  </tr>
</table>

## Highlights

- **Symmetric 180-deg Wing Layout:** Left wing maps bass-up to treble-down (`12 -> 6` o'clock); right wing is mirrored and rotated 180 deg (`6 -> 12` o'clock) to form a balanced closed ring with no pulsing inner radius.
- **Dual-Window FFTW3F DSP (`20 Hz - 20 kHz`):** Combines an 8192-sample window (zero-padded to 32768 bins with sub-bin PSD interpolation) for tight sub-bass separation and a 2048-sample high-frequency window for crisp transients.
- **5 Configurable Frequency Zones:** Independently tune ray shares, frequency bounds, per-zone gain, local vs global AGC loudness tracking (`influence`), and per-zone sensitivity with calm deadzone damping.
- **360-deg Cyclic Blending:** Smooth parameter feathering and a 5-tap closed-ring seam filter across both internal zone boundaries and the 12 / 6 o'clock center seams.
- **Live Controls & Hot Reload:** Adjust height, gain, sensitivity, decay, and ray count live; save to `$XDG_CONFIG_HOME/vizdial/config.ini` (`~/.config/vizdial/config.ini`), or edit the config/shader directly with instant hot-reload.
- **Native KDE Wayland Frosted Blur:** Uses `KF6WindowSystem` rounded blur regions and isolates Qt styling via `Fusion` so third-party widget themes (`Kvantum` / `Darkly`) never overwrite rounded blur corners.
- **Desktop-App Ready:** Ships a desktop entry, scalable SVG and raster icon, a proper window/taskbar icon, and a Wayland `app_id` / X11 `StartupWMClass` of `vizdial` — launch it from an icon with no terminal, or right-click for demo/fullscreen actions.

## Dependencies

**Arch Linux:**

```bash
sudo pacman -S --needed cmake pkgconf qt6-base qt6-wayland kwindowsystem fftw libpulse libglvnd hicolor-icon-theme
```

- **Optional runtime:** `pipewire-pulse` (or PulseAudio) for live `@DEFAULT_MONITOR@` / EasyEffects capture, and `cava` for automatic Matugen palette sync.
- **Optional build:** `kwindowsystem` (`cmake` auto-detects it); without it, Vizdial builds and runs normally with translucent rounded rendering and no KWin blur calls.

## Build & Install

```bash
cmake -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j"$(nproc)"
```

Run directly from `build/` (the shader and default config are compiled in as resources):

```bash
./build/vizdial --demo
```

Or install system-wide:

```bash
sudo cmake --install build
```

### Arch Linux Package

Install the prebuilt release package with `pacman`:

```bash
sudo pacman -U https://github.com/namanyt/vizdial/releases/download/v0.1.0/vizdial-0.1.0-1-x86_64.pkg.tar.zst
```

Or build from source with [`packaging/arch/PKGBUILD`](packaging/arch/PKGBUILD):

```bash
git clone https://github.com/namanyt/vizdial && cd vizdial/packaging/arch && makepkg -si
```

## Launch From an Icon (Desktop Integration)

Vizdial is a real GUI app — no terminal window is opened when you launch it. How the launcher gets registered depends on how you built it:

Installed builds: `sudo cmake --install build` (or the Arch package) already install `vizdial.desktop`, the SVG icon and a 256px PNG into the system data directories. Vizdial then shows up in your application menu as "Vizdial"; right-clicking the entry offers "Launch Demo Spectrum" and "Launch Fullscreen".

Local dev builds: register a user-level launcher pointing straight at your build binary, with no root and no need for it to be on `PATH`:

```bash
cmake --build build --target launcher-user
# equivalent to:
./scripts/install-launcher.sh --binary "$PWD/build/vizdial"
```

That writes `~/.local/share/applications/vizdial.desktop` plus icons under `~/.local/share/icons/hicolor`, so the icon in your app menu runs that exact binary. Add `--desktop-icon` to also drop a clickable launcher on `~/Desktop`, and use `--uninstall` to remove everything the script created. `XDG_DATA_HOME` is honored if you use a custom data directory. If the icon does not appear immediately, restart your application launcher or log out and back in.

The app itself sets a bundled PNG window icon and declares `vizdial` as its desktop file name (matching `vizdial.desktop`), which gives it a consistent icon in the dock/taskbar and matches it to the launcher on both Wayland and X11.

## Usage & CLI Flags

```bash
vizdial                 # live PipeWire/PulseAudio monitor (@DEFAULT_MONITOR@)
vizdial --demo          # synthetic demo spectrum
vizdial --zones         # print active 5-zone ray allocation & DSP settings
vizdial --bars 224      # rays per wing (full circle = 2 * N, up to 256)
vizdial --stereo        # stereo L/R wings instead of mono exact mirror
vizdial --monochrome    # silver-white monochrome palette
vizdial --ee            # capture easyeffects_sink.monitor
vizdial -f              # start fullscreen
```

| Flag | Description | Default / Range |
|---|---|---|
| `-f`, `--full`, `--fullscreen` | Start fullscreen | Windowed (`840 x 840`) |
| `--ee`, `--easyeffects` | Capture `easyeffects_sink.monitor` | `audio.source = auto` |
| `--source <SRC>` | Explicit PipeWire / PulseAudio monitor source | `@DEFAULT_MONITOR@` |
| `--bars <N>` | Rays per wing (full circle = `2 * N`) | `224` (`16`–`256`) |
| `--low <HZ>` / `--high <HZ>` | Zone 1 low / Zone 5 high cutoff (Hz) | `20` / `20000` |
| `--zones` | Print active 5-zone allocation & exit | — |
| `--decay <MS>` | Snappy release decay (ms) | `20.0` (`2.0`–`250.0`) |
| `--gain <FLOAT>` | Global gain multiplier | `1.05` (`0.2`–`5.0`) |
| `--sens <FLOAT>` | Global sensitivity (`< 1.0` calmer) | `1.00` (`0.10`–`2.00`) |
| `--width <PX>` / `--height <PX>` | Override window dimensions | `840` x `840` |
| `--stereo` / `--exact` | Stereo L/R wings vs mono mirror | `exact` |
| `--monochrome` | Force silver-white monochrome palette | `auto` |
| `--demo` | Render synthetic test spectrum | Off |
| `-h`, `--help` | Show CLI help | — |

## Live Keyboard & Mouse Controls

| Input | Action |
|---|---|
| `Drag` / `Double-click` | Move frameless window / Toggle fullscreen (`F`, `F11`) |
| `Up` / `Down`, `+` / `=` / `-`, `Scroll` | Adjust radial bar height (`max_length`) |
| `1`–`5` / `0` | Select Zone `1`–`5` (`20–100`, `100–250`, `250–1000`, `1000–6000`, `6000–20000` Hz) / Deselect all zones |
| `Shift` + `Up` / `Down` | Adjust selected zone gain or global gain |
| `Shift` + `Left` / `Right` | Adjust selected zone sensitivity or global sensitivity |
| `,` / `.` (`<` / `>`) | Decrease / increase selected zone (or all zones) local loudness tracking (`influence`) |
| `Left` / `Right` | Decrease / increase ray count in steps of `8` (`24`–`256` per wing, `48`–`512` total) |
| `[` / `]` | Decrease / increase release decay (`2`–`100` ms) |
| `M` / `C` / `Z` | Toggle `exact` / `stereo` · Toggle `auto` / `monochrome` · Show zone summary toast |
| `S` / `R` | Save current tweaks to `config.ini` · Force reload config & shader |
| `Esc` / `Q` | Quit (`SIGINT` / `SIGTERM` also exit cleanly) |

## Configuration & Customization

On first launch, Vizdial writes a commented default configuration to `$XDG_CONFIG_HOME/vizdial/config.ini` (`~/.config/vizdial/config.ini`):

- **5 Frequency Zones (`[zones]`):** Independently configure `min_hz`, `max_hz`, `share`, `gain`, `influence`, `sensitivity`, and `zone_blend_rays` (`10.0`), or disable zoning (`enabled = false`) for a single log span across `[lower_cutoff_freq, higher_cutoff_freq]`.
- **Window & Visuals (`[window]`, `[visual]`, `[audio]`):** Customize dimensions, `corner_radius`, `bg_opacity`, `border_opacity`, `hover_hint`, `framerate` (`30`–`240`, default `120`), `rays_per_wing`, `base_radius`, `max_length`, `ray_width_px`, `ring_opacity`, and `tip_glow`.
- **Custom Fragment Shader:** Copy [`shaders/radial.frag`](shaders/radial.frag) to `~/.config/vizdial/radial.frag` (`$XDG_CONFIG_HOME/vizdial/radial.frag`) to edit GLSL live with automatic hot-reload (alongside `config.ini`, `kdeglobals`, and `cava/themes/matugen`).
- **Colors (`[colors]`):** `mode = auto` tracks `~/.config/kdeglobals` (`Colors:Complementary`, `AccentColor`) and optional `~/.config/cava/themes/matugen`; `mode = monochrome` switches to crisp silver/white; `mode = custom` uses explicit hex/RGB `bg_color`, `border_color`, `ring_color`, and ray gradient colors.
- **Non-KDE Compositors (Hyprland / Sway / Picom):** Vizdial renders transparent window corners with an anti-aliased SDF rim (`corner_radius` in px); enable compositor blur rules for class/app ID `vizdial`, or raise `bg_opacity`.

## License

GNU General Public License v3.0 or later — see [LICENSE](LICENSE).
