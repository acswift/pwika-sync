#!/usr/bin/env bash

#  last-owner.sh
#  Pwika Sync
#
#  Created by Rajesh Ramachandrakurup on 6/2/21.
#
#  fetches the file saying who changed the site last
#  the password comes from the app in RSYNC_PASSWORD, which rsync reads
#  by itself, so it never appears in the arguments or the Sync Log

rsync_path="$1"
last_modified_relative_path="$2"
remote_connection="$3"
success="$4"

exclusions=(
    --exclude ".DS_Store"
    --exclude ".swp"
    --exclude ".git"
    --exclude ".command"
    --exclude ".pwd"
    --exclude "Sync Log.txt"
)

"$rsync_path" -azq --delete "${exclusions[@]}" "$remote_connection/$last_modified_relative_path" "SYNC/$last_modified_relative_path" && echo "$success"
