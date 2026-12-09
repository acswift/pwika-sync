#!/usr/bin/env bash

#  check-connection.sh
#  Pwika Sync
#
#  Created by Rajesh Ramachandrakurup on 6/2/21.
#
#  checks the login with a dry run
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

"$rsync_path" -azq -n --stats "${exclusions[@]}" "$remote_connection" && echo "$success"
