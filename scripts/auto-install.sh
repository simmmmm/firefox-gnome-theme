#! /usr/bin/env bash

firefoxInstallationPaths=(
    # Firefox
    ~/.mozilla/firefox # Package
    "${XDG_CONFIG_HOME:-$HOME/.config}/mozilla/firefox" # Package (XDG)
    ~/.var/app/org.mozilla.firefox/config/mozilla/firefox/ # Flatpak
    ~/.var/app/org.mozilla.firefox/.mozilla/firefox # Flatpak (old)
    ~/snap/firefox/common/.mozilla/firefox # Snap
    "$HOME/Library/Application Support/Firefox" # MacOS Package
    ~/AppData/Roaming/Mozilla/Firefox # Microsoft Windows

    # Librewolf
    ~/.librewolf # Package
    "${XDG_CONFIG_HOME:-$HOME/.config}/librewolf/librewolf" # Package (XDG)
    ~/.var/app/io.gitlab.librewolf-community/.librewolf # Flatpak

    # Floorp
    ~/.floorp # Package
    ~/.var/app/one.ablaze.floorp/.floorp # Flatpak

    # Waterfox
    ~/.var/app/net.waterfox.waterfox/.waterfox # Flatpak
    
)

installScript="$(cd "$(dirname "$0")" && pwd)/install.sh"
foldersFoundCount=0

for folder in "${firefoxInstallationPaths[@]}"; do
    if [ -f "$folder/profiles.ini" ]; then
        bash "$installScript" -f "$folder"
        foldersFoundCount=$((foldersFoundCount + 1))
    fi
done

if [ $foldersFoundCount = 0 ]; then
    echo "No Firefox folder found."
    exit 1
fi

echo "Restart Firefox to see the theme."
