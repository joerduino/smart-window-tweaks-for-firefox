# Smart Window Tweaks for Firefox

[![Checks](https://github.com/joerduino/smart-window-tweaks-for-firefox/actions/workflows/checks.yml/badge.svg)](https://github.com/joerduino/smart-window-tweaks-for-firefox/actions/workflows/checks.yml)

Widgets, shortcuts, wallpapers and a few fixes for Firefox's **Smart Window** new tab, in one script.

![Smart Window with widgets, shortcuts and the dark desert wallpaper](docs/smart-window-dark.png)

| What | Details |
|---|---|
| **Widgets** | World clocks, weather and a checklist under the Smart Window box. Click the clocks or the weather to set them up (add or remove cities, 24h/12h, °C/°F). Drag a card by its header to reorder. |
| **Shortcuts** | A row of your sites under the widgets. It starts empty: point at the space under the widgets and click **Add shortcuts**. Right-click a shortcut, or the gear beside the row, to edit, reorder or remove them (up to 8). Firefox's own row of big site tiles is turned off, so the page has one row of shortcuts ([how to bring it back](#settings)). |
| **Wallpapers** | Firefox's own desert wallpapers behind the Smart Window, a dark one and a light one that follow your system's appearance. Use another Firefox wallpaper, any image, or none. The full-page chat gets matching colors and readable code blocks, quotes and links. |
| **Firefox heading** | Firefox's logo and wordmark instead of the "Smart Window" heading. |
| **Still placeholder** | The Smart Window box cycles its hints with an animation that keeps Firefox repainting about 200 times a second (up to ~40% CPU while the tab is open). The first hint now stays still. |
| **Cursor in the address bar** | A new tab puts the cursor in the address bar, not in the Smart Window box. |
| **Chat next to the page** | With the sidebar on the right, Firefox puts the Smart Window chat on the far left. It goes back next to the page. |
| **Unload idle tabs** | Tabs you haven't looked at for 10 minutes are unloaded to free memory, with Firefox's own rules: never the current tab, a pinned tab, or a tab playing sound or using the camera or microphone. They reload when you click them. |

![The same page with the light desert wallpaper](docs/smart-window-light.png)

Right after installing, before you add any shortcuts: Firefox's own tiles are gone, and **Add shortcuts** shows when you point under the widgets. The clock and the weather start with where you are (or the city of your time zone).

![A fresh install: one clock, the weather, an empty checklist and the Add shortcuts button](docs/smart-window-first-run.png)

## Requirements

- Firefox with Smart Window turned on, on **macOS** or **Windows**. Tested with Firefox 161. On every change, and every week, GitHub installs it on a Windows and a macOS machine, starts Firefox and checks that the script loads (the **Checks** badge above). If something doesn't work for you, please [open an issue](../../issues).
- Not for the Microsoft Store version of Firefox, which can't be changed. Get Firefox from [firefox.com](https://www.firefox.com).
- On Linux, see [Manual install](#manual-install) (untested).

## Install

Download this repository (**Code → Download ZIP**) and unzip it. Then:

**macOS.** In Terminal, run the installer from that folder:

```bash
sh install.sh
```

For a Firefox that isn't in `/Applications` (Nightly, Developer Edition), pass its path: `sh install.sh "/Applications/Firefox Nightly.app"`. If it says it has no permission, run `sudo sh install.sh`. Then quit Firefox completely (Cmd+Q) and open it again.

**Windows.** Double-click **`install-windows.cmd`**. It finds Firefox, asks for administrator permission (Firefox lives in Program Files) and copies two files. If Windows warns that the file comes from the internet, confirm that you want to run it. Then close every Firefox window and open it again. For a Firefox in another folder: `install-windows.cmd -FirefoxDir "D:\Apps\Mozilla Firefox"`.

To check that it worked, open `about:config` and search for `smartwindow.tweaks`. The settings listed below should appear, plus two that hold the checklist itself (`widgets.notes`, `widgets.notes.completedOpen`).

**Firefox updates:** Firefox's own updates keep the script. Run the installer again only if you reinstall Firefox from a fresh download, or after editing the script.

## Settings

Everything is in `about:config`, under `smartwindow.tweaks.*`. Changes apply right away, except where noted. To go back to a default, click the reset arrow next to the setting.

| Setting | Default | What it does |
|---|---|---|
| `widgets` | `clocks,weather,notes` | Which widgets show, and in what order. Empty = none. |
| `widgets.shortcuts` | `[]` | Your shortcuts, as JSON `[{"name": "…", "url": "…"}]`. Easier to edit from the page. |
| `widgets.clocks` | empty | Your clocks (set from the page). Empty = the clocks of Firefox's classic new tab, or your own time zone. |
| `widgets.clocks.hour12` | `false` | 12-hour clocks. |
| `widgets.weather.place` | empty | Weather city (set from the page). Empty = where you are. |
| `widgets.weather.units` | `c` | `c` or `f`. |
| `wallpaper` | `firefox-desert-dark` | Image used in dark mode: the name of one of Firefox's own wallpapers, a path (`~/Pictures/sky.jpg`, `C:\Users\you\Pictures\sky.jpg`), a `file://` URL, or an `https://` image (downloaded once and kept in your profile). Empty = Firefox's own look. |
| `wallpaper.position` / `.dim` / `.theme` | `center left` / `0.3` / `dark` | CSS position of the image, how much to darken it (0 to 1) so text stays readable, and the color scheme over it: `dark` (light text, for dark images) or `light` (dark text). |
| `wallpaper.light` (+ `.position`, `.dim`, `.theme`) | `firefox-desert-light` (+ `center left`, `0`, `light`) | The same for light mode. Empty = use the dark-mode set all the time. |
| `firefoxHeading` | `true` | Firefox's logo instead of the Smart Window heading. |
| `focusAddressBar` | `true` | Cursor in the address bar on a new tab. Read when a tab opens. |
| `unloadTabsAfterMinutes` | `10` | Minutes before an idle tab is unloaded. `0` = never. |
| `debug` | `false` | Also writes `smartwindow-tweaks.log` in your profile folder. |

One Firefox setting also gets a new default: **`browser.newtabpage.activity-stream.feeds.topsites`** is `false`, which hides Firefox's own row of big site tiles (Wikipedia, YouTube…) above the widgets. Set it to `true` to see them again. It's only a default, so your choice wins, and it goes back to Firefox's default when you uninstall.

The still placeholder, the chat position and the chat's styling (readable code blocks, quotes and links, no blur strip under its buttons) have no setting: remove the script to undo them.

## What goes online

These requests go out from your browser:

- **Mozilla's wallpaper server**, for Firefox's own wallpapers (and the server of any `https://` wallpaper you set). They aren't included in this repository: each one is downloaded once, at startup or when first needed, Firefox's own are checked against the fingerprint in Mozilla's wallpaper list, and all are kept in a `smartwindow-tweaks` folder in your Firefox profile. Until then, the page shows Firefox's normal look.
- **Mozilla's weather service** (AccuWeather), the same one Firefox's classic new tab uses. Every 30 minutes while a Smart Window tab is open.
- **[Open-Meteo](https://open-meteo.com)** for city search, for the weather when Mozilla's service has nothing for your city, and, when Mozilla can't tell where you are, once per session to find your time zone's city.
- **[OpenStreetMap Nominatim](https://nominatim.openstreetmap.org)**, once per city (the one you choose, or your time zone's city once per session), to get its region code.

"Where you are" comes from Mozilla's location service where Firefox has it on. Elsewhere it uses the city of your system's time zone, and you can pick another city from the weather panel. Nothing else leaves your computer: your checklist, shortcuts and settings live in your Firefox profile.

## Uninstall

On macOS run `sh uninstall.sh`; on Windows double-click **`uninstall-windows.cmd`**. Then restart Firefox. Firefox's row of site tiles comes back. Your `smartwindow.tweaks.*` settings stay in `about:config` but do nothing; reset them there if you like. The downloaded wallpapers stay in the `smartwindow-tweaks` folder of your profile (`about:profiles` → Open Folder); delete it if you like.

## How it works, and the risks

It uses **AutoConfig**, a Firefox feature for administrators: at startup, Firefox runs a script from its own install folder with full browser privileges. The installer adds two files to Firefox's own folder (`Firefox.app/Contents/Resources` on macOS, `C:\Program Files\Mozilla Firefox` on Windows): `defaults/pref/autoconfig.js` (tells Firefox to load the script) and `smartwindow-tweaks.cfg` (the script).

- **Checked automatically.** Besides installing it on Windows and macOS, [the checks](.github/workflows/checks.yml) confirm the script contacts no server outside the list in [What goes online](#what-goes-online).
- **Read the script before you run it.** Anything installed this way can do anything Firefox can. It's one commented file: [`smartwindow-tweaks.cfg`](smartwindow-tweaks.cfg).
- **Smart Window is new and changes often.** The script hooks into its internals. When a Firefox release changes one of them, that part stops working and the rest keeps going. Check this repository for updates.
- **Not affiliated with Mozilla.**

### Already using AutoConfig

Firefox loads only one AutoConfig script. If you already have one, the installer stops without changing anything. To use both, paste the contents of `smartwindow-tweaks.cfg` (everything after its first comment line) at the end of your own script.

### Manual install

Copy the files into Firefox's install folder: `autoconfig.js` to `defaults/pref/autoconfig.js` and `smartwindow-tweaks.cfg` next to the Firefox program. `autoconfig.js` must keep Unix line endings. On Linux the folder depends on how Firefox was installed (often `/usr/lib/firefox/`); Snap and Flatpak builds can't be changed this way. Untested.

## Credits and license

- The script is released under the [MIT License](LICENSE).
- The desert wallpapers are Firefox's own new-tab wallpapers, © Mozilla. They are not part of this repository: the script downloads them from Mozilla's servers, where Firefox gets them too.
- Site logos come from [Simple Icons](https://simpleicons.org) (CC0). The brands belong to their owners.
- Firefox and the Firefox logo are trademarks of the Mozilla Foundation. The heading uses the logo files already inside Firefox.
