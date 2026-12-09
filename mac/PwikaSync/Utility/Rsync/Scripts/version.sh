#!/usr/bin/env bash

#  version.sh
#  Pwika Sync
#
#  Created by Rajesh Ramachandrakurup on 6/2/21.
#
#  prints the version of the bundled rsync
#  the password comes from the app in RSYNC_PASSWORD, which rsync reads
#  by itself, so it never appears in the arguments or the Sync Log

rsync_path="$1"
success="$2"

"$rsync_path" --version && echo "$success"
