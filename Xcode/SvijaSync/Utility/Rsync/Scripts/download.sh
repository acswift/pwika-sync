#!/usr/bin/env bash

#  download.sh
#  Pwika Sync
#
#  Created by Rajesh Ramachandrakurup on 6/2/21.
#
#  copies the site from the server into the local SYNC folder
#  the password comes from the app in RSYNC_PASSWORD, which rsync reads
#  by itself, so it never appears in the arguments or the Sync Log

rsync_path="$1"
remote_connection="$2"
success="$3"

exclusions=(
    --exclude ".swp"
    --exclude ".git"
    --exclude ".command"
    --exclude ".pwd"
    --exclude "Sync Log.txt"
)

"$rsync_path" -azq --delete "${exclusions[@]}" "$remote_connection" "SYNC/" && echo "$success"
