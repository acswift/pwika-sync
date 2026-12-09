#!/usr/bin/env bash

#  upload.sh
#  Pwika Sync
#
#  Created by Rajesh Ramachandrakurup on 6/2/21.
#
#  copies the local SYNC folder to the server
#  the password comes from the app in RSYNC_PASSWORD, which rsync reads
#  by itself, so it never appears in the arguments or the Sync Log

rsync_path="$1"
remote_connection="$2"
success="$3"

exclusions=(
    --exclude ".DS_Store"
    --exclude ".swp"
    --exclude ".git"
    --exclude ".command"
    --exclude ".pwd"
    --exclude "Sync Log.txt"
)

# only SVG files belong in SVG Files (the extglob pattern keeps my.file.svg)
shopt -s extglob
svg_folder="SYNC/SYSTEM/SVG Files/"
rm -rf "$svg_folder"!(*.svg)

"$rsync_path" -azq --delete "${exclusions[@]}" "SYNC/" "$remote_connection" && echo "$success"
