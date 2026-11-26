<img src="icon.svg" alt="Firefox GNOME theme" width="128" align="left"/>

# Firefox GNOME theme

CSS that makes Firefox look like a GNOME Adwaita app.

<br>

A fork of [rafaelmardojai/firefox-gnome-theme](https://github.com/rafaelmardojai/firefox-gnome-theme) that ships fixes as soon as they are in. `master` follows the current Firefox release, 161 at the moment.

![Screenshot of the theme](screenshot.png)

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/simmmmm/firefox-gnome-theme/master/scripts/install-by-curl.sh | bash
```

Restart Firefox. Run the same command again to update.

It installs in every profile it finds: Firefox as a package, Flatpak or Snap, LibreWolf, Floorp and Waterfox. If `userChrome.css` or `userContent.css` imports another theme, that import is removed and the old file is kept next to it as `.bak`. Your own CSS goes in `customChrome.css` and `customContent.css` inside the theme folder, they survive updates.

### From a clone

```sh
git clone https://github.com/simmmmm/firefox-gnome-theme.git
cd firefox-gnome-theme
./scripts/auto-install.sh                          # every profile found
./scripts/install.sh -p pc8577yz.default-release   # one profile
./scripts/install.sh -f ~/.mozilla/icecat          # another Firefox folder
```

### Uninstall

In your profile folder (`about:support` > Profile Directory) remove `chrome/firefox-gnome-theme` and the theme's import line from `chrome/userChrome.css` and `chrome/userContent.css`. The prefs the installer added to `user.js` are listed in `configuration/user.js`.

## Options

Create the pref as a boolean in `about:config`, set it to `true` and restart Firefox.

| Pref | What it does |
| --- | --- |
| `gnomeTheme.hideSingleTab` | Hide single tab |
| `gnomeTheme.normalWidthTabs` | Normal width tabs |
| `gnomeTheme.swapTabClose` | Swap tab close button position |
| `gnomeTheme.bookmarksToolbarUnderTabs` | Bookmarks toolbar under tabs |
| `gnomeTheme.activeTabContrast` | Active tab contrast |
| `gnomeTheme.closeOnlySelectedTabs` | Close only selected tabs |
| `gnomeTheme.systemIcons` | System icons |
| `gnomeTheme.noThemedIcons` | No themed Icons |
| `gnomeTheme.symbolicTabIcons` | Symbolic tab icons |
| `gnomeTheme.hideWebrtcIndicator` | Hide WebRTC indicator |
| `gnomeTheme.hideUnifiedExtensions` | Hide unified extensions button |
| `gnomeTheme.dragWindowHeaderbarButtons` | Drag window from headerbar buttons |
| `gnomeTheme.tabsAsHeaderbar` | Tabs as headerbar |
| `gnomeTheme.oledBlack` | OLED black theme |
| `gnomeTheme.allTabsButtonOnOverflow` | Show "List All Tabs" button on overflow |
| `gnomeTheme.allTabsButton` | Show "List All Tabs" button |
| `gnomeTheme.tabAlignLeft` | Align tab title and icon to left |
| `gnomeTheme.bookmarksOnFullscreen` | Bookmarks bar in fullscreen |
| `gnomeTheme.extensions.adaptiveTabBarColour` | Adaptive Tab Bar Colour support |

## Troubleshooting

- **Nothing changed:** `toolkit.legacyUserProfileCustomizations.stylesheets` must be `true` in `about:config`. The installer sets it.
- **Black icons:** `svg.context-properties.content.enabled` must be `true`.
- **Sharp window corners:** set `layers.acceleration.force-enabled` to `true` on Wayland, or create `mozilla.widget.use-argb-visuals` as `true` on X11.

## Development

Open the developer tools, and in their settings enable "browser chrome and add-on debugging toolboxes" and "remote debugging". Ctrl+Alt+Shift+I then inspects the browser UI.

## Credits

Developed by [Rafael Mardojai CM](https://github.com/rafaelmardojai) and [contributors](https://github.com/rafaelmardojai/firefox-gnome-theme/graphs/contributors), based on [Luna Kurame](https://github.com/lunakurame/firefox-gnome-theme)'s original work. [Unlicense](LICENSE).
