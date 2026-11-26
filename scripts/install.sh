#!/usr/bin/env bash

THEMEDIRECTORY=$(cd "$(dirname $0)" && cd .. && pwd)
FIREFOXFOLDER="${XDG_CONFIG_HOME:-$HOME/.config}/mozilla/firefox"
PROFILENAME=""


# Get options.
while getopts 'f:p:t:' flag; do
	case "${flag}" in
	f) FIREFOXFOLDER="${OPTARG}" ;;
	p) PROFILENAME="${OPTARG}" ;;
	*)
		echo "Gnome Theme Install Script:"
		echo "  -f <firefox_folder_path>. Set custom Firefox folder path."
		echo "  -p <profile_name>. Set custom profile name."
		echo "  -h to show this message."
		exit 0
		;;
	esac
done

# A wrapper around the `sed` command to handle platform-specific differences.
#
# sed in BSD platforms need this extra argument when using '-i' to specify no backup file.
function _sed(){
  if [[ "$OSTYPE" == *"linux"* ]] || [[ "$OSTYPE" == *msys* ]]; then
    sed "$@"
    return $?
  fi

  if [[ "$1" == "-i" ]]; then
    shift 1
    sed -i '' "$@"
    return $?
  fi

  sed "$@"
}

# Make this theme's import the first line of a user CSS file.
#
# Any other line importing a `userChrome.css`/`userContent.css` is the entry
# point of another theme, or an older copy of this one. Two themes stacked give
# a broken UI, so those lines go; the rest of the file is kept.
function setImport(){
	local FILE="$1"
	local PATTERN="@import .*/$FILE"

	if [ -f "$FILE" ] && grep -E "$PATTERN" "$FILE" | grep -qv "\"firefox-gnome-theme/"; then
		cp "$FILE" "$FILE.bak"
		echo "Removed another theme's import from $FILE, the old file is kept as $FILE.bak" >&2
	fi

	{
		echo "@import \"firefox-gnome-theme/$FILE\";"
		[ -f "$FILE" ] && grep -vE "$PATTERN" "$FILE" | grep -v '^[[:space:]]*$'
	} > tmpfile
	mv tmpfile "$FILE"
}

function saveProfile(){
	local PROFILE_PATH="$1"

	cd "$FIREFOXFOLDER/$PROFILE_PATH" || { echo "FAIL, Firefox profile path was not found."; exit 1; }
	# Create a chrome directory if it doesn't exist.
	mkdir -p chrome
	cd chrome || { echo "FAIL, couldn't create chrome dir in $PWD, please check if there's something else named 'chrome'."; exit 1; }

	# Copy the theme inside, without the files only the repo needs.
	echo "Copying theme in $PWD" >&2
	mkdir -p firefox-gnome-theme
	tar -C "$THEMEDIRECTORY" --exclude=.git --exclude=.github --exclude=screenshot.png -cf - . \
		| tar -xf - -C firefox-gnome-theme \
		|| { echo "FAIL, couldn't copy to $PWD/firefox-gnome-theme, please check if there's something with that name that is not a dir."; exit 1; }

	setImport userChrome.css
	setImport userContent.css

	cd ..

	echo "Set configuration to user.js file" >&2

 	theme_prefs=()
	while IFS= read -r line; do
		theme_prefs+=("$line")
	done < <(grep "user_pref" chrome/firefox-gnome-theme/configuration/user.js)
  
	theme_prefs_unvalued=()
	while IFS= read -r line; do
		theme_prefs_unvalued+=("$line")
	done < <(grep "user_pref" chrome/firefox-gnome-theme/configuration/user.js | cut -d'"' -f 2)

	if [ ! -f "user.js" ]; then
		cp chrome/firefox-gnome-theme/configuration/user.js .
	else
		cp user.js user.js.bak
		OLDIFS=$IFS
		IFS='/'
		for t in "${theme_prefs_unvalued[@]}"; do
			_sed -i "/$t/d" "user.js"
		done
		for f in "${theme_prefs[@]}"; do
			echo "$f" >> "user.js"
		done
		IFS=$OLDIFS
	fi
	echo "Done." >&2
	cd ..
}

PROFILES_FILE="${FIREFOXFOLDER}/profiles.ini"
if [ ! -f "${PROFILES_FILE}" ]; then
	>&2 echo "FAIL, please check Firefox installation, unable to find 'profile.ini' at ${FIREFOXFOLDER}."
	exit 1
fi
echo "'profiles.ini' found in ${FIREFOXFOLDER}"

PROFILES_PATHS=($(grep -E "^Path=" "${PROFILES_FILE}" | tr -d '\n' | _sed -e 's/\s\+/SPACECHARACTER/g' | _sed 's/Path=/::/g' ))
PROFILES_PATHS+=::

PROFILES_ARRAY=()
if [ "${PROFILENAME}" != "" ];
	then
		echo "Using ${PROFILENAME} profile"
		PROFILES_ARRAY+=${PROFILENAME}
else
	echo "Finding all available profiles";
	while [[ "$PROFILES_PATHS" ]]; do
		PROFILES_ARRAY+=( "${PROFILES_PATHS%%::*}" )
		PROFILES_PATHS=${PROFILES_PATHS#*::}
	done
fi


if [ ${#PROFILES_ARRAY[@]} -eq 0 ]; then
	echo "FAIL, no Firefox profile found in $PROFILES_FILE".;

else
	for i in "${PROFILES_ARRAY[@]}"
	do
		if [[ -n "$i" ]];
		then
			echo "Installing theme for $(sed 's/SPACECHARACTER/ /g' <<< $i) profile.";
			saveProfile "$(sed 's/SPACECHARACTER/ /g' <<< $i)"
		fi;
	done
fi
