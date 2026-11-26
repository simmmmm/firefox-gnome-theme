#!/usr/bin/env bash

# Download the theme and install it in every Firefox profile found.
# This takes the branch as it is, not the latest release, so a fix is there
# as soon as it lands.

set -e

REPO="${REPO:-simmmmm/firefox-gnome-theme}"
BRANCH="${BRANCH:-master}"

WORKDIR=$(mktemp -d)
trap 'rm -rf "$WORKDIR"' EXIT

curl -fsSL "https://github.com/$REPO/tarball/$BRANCH" | tar -xz -C "$WORKDIR" --strip-components=1

bash "$WORKDIR/scripts/auto-install.sh"
