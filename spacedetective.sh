#!/bin/sh
printf '\033c\033]0;%s\a' Signal
base_path="$(dirname "$(realpath "$0")")"
"$base_path/spacedetective.x86_64" "$@"
