#!/usr/bin/env bash

# vim: set foldmethod=marker fmr=\#—,\#\# :

#:::::::::::::::::::::::::::::::::::::::: pwika-sync.sh
#
#   keeps a Pwika site's SYNC folder identical to the one on the server
#
#   1. install rsync, once:  brew install rsync
#   2. fill in the two lines below, from the welcome email
#   3. put this script in the site's project folder and run it
#
#   the SYNC folder is created next to the script by the first download
#   the password is asked for once, then kept in the macOS Keychain

site='example.pwika.com'
user='example'

#———————————————————————————————————————— settings

version='1.2.0'
interval=5                  # seconds between two uploads
min_folders=6               # a complete site has at least this many in SYNC/SYSTEM

remote="$user@$site::$user/SYNC"
editor_file='SYSTEM/Synchronization/Last Modified.txt'    # same file as Pwika Sync
name_file='.name'

# same list as Pwika Sync; anything excluded is never deleted either
exclusions=(
  --exclude '.DS_Store'
  --exclude '.swp'
  --exclude '.git'
  --exclude '.command'
  --exclude '.pwd'
  --exclude 'Sync Log.txt'
)
##
#———————————————————————————————————————— state

pass=''                     # the site's password, once known
unsaved=''                  # 1 if it was just typed, so isn't in the Keychain yet
connected=''                # 1 once the server has accepted it
name=''                     # the person using the script
editor=''                   # the last person to change the site
error=''                    # what rsync said when it failed
status=''                   # the message at the bottom of the screen
##
#———————————————————————————————————————— text

key_up='U'
key_down='D'
key_name='N'
key_quit='Q'
key_yes='Y'
key_no='N'

bold=$'\e[1m'
none=$'\e[0m'
bar='———————————————————————————————————————————————————————————————————————————'

intro_1='The folder SYNC contains your website.'
intro_2='Download to get the latest version, upload while you work.'

label_site='website:'
label_user='   user:'
label_name='   name:'
label_up='your computer -> site:'
label_down='your computer <- site:'
word_up="$bold$key_up${none}pload"
word_down="$bold$key_down${none}ownload"

ask_command="Choose an option ($bold$key_quit$none to quit)"
ask_name='What is your first name?'
ask_password="Password for $user"
ask_retry="Press return to try again ($bold$key_quit$none to quit)"
ask_replace_local='Overwrite files on your computer?'
ask_replace_site='Overwrite website files?'

warn_replace_local='This will replace folder "SYNC" on your computer'
warn_editor='Site was last modified by'
warn_updated='The site has been updated: download before uploading'
warn_name='2-30 letters, dash, period & space — no accents'

msg_invalid="Invalid choice — press $key_quit to close"
msg_wait='Do not close this window'
msg_downloading="Downloading from $site — please wait..."
msg_downloaded='Download complete'
msg_uploading='press space to stop'
msg_uploaded='Uploading stopped'
msg_canceled='Canceled'
msg_connecting="Connecting to $site..."
msg_password='Wrong user or password: try again, or control-C to quit'
msg_failed='Synchronization failed'
msg_nothing='Nothing to upload: the SYNC folder is missing or incomplete'
##

#:::::::::::::::::::::::::::::::::::::::: functionality
#
#   bash needs a function defined before it is called, so main() reads
#   as the table of contents here, and the call is the last line of the file

main(){
  local key

  # SYNC is next to the script, wherever the script is run from
  cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

  check_settings
  find_rsync

  # leaves Terminal in order, even after control-C
  trap 'stty sane 2> /dev/null; echo' EXIT

  show_screen
  load_name
  until connect; do retry_or_quit; done

  while true; do
    show_screen
    show_status "$status"
    ask "$ask_command"
    key="$REPLY"
    status=''
    show_status

    case "$key" in
      "$key_up")    upload ;;
      "$key_down")  download ;;
      "$key_name")  change_name ;;
      "$key_quit")  close_window ;;
      *)            status="$msg_invalid" ;;
    esac
  done
}
##

#:::::::::::::::::::::::::::::::::::::::: main functions

#———————————————————————————————————————— download
#
#   always asks before replacing files that are already there

download(){
  connect || return

  if [[ -n "$(ls SYNC 2> /dev/null)" ]]; then
    if [[ -n "$editor" && "$editor" != "$name" ]]; then
      show_status "$warn_editor $editor"
    else
      show_status "$warn_replace_local"
    fi
    confirm "$ask_replace_local" || { status="$msg_canceled"; return; }
  fi

  show_line 21 "$bold$msg_downloading$none"
  show_status "$msg_wait"

  if run_rsync "$remote/" 'SYNC/'; then
    status="$msg_downloaded"
  else
    status="$msg_failed: $error"
  fi
}
##
#———————————————————————————————————————— upload
#
#   uploads every few seconds until the space bar is pressed
#   SYNC is checked each time: --delete would empty the site if it vanished

upload(){
  local key='' mark count=0

  sync_is_complete || { status="$msg_nothing"; return; }
  connect          || return

  if [[ -n "$editor" && "$editor" != "$name" ]]; then
    case "$editor" in
      *[Cc]reated*)  show_status ;;
      *[Uu]pdated*)  show_status "$warn_updated" ;;
      *)             show_status "$warn_editor $editor" ;;
    esac
    # a brand-new site has no one's work to overwrite
    if [[ "$editor" != *[Cc]reated* ]]; then
      confirm "$ask_replace_site" || { status="$msg_canceled"; return; }
    fi
  fi

  mkdir -p "SYNC/${editor_file%/*}"
  printf '%s' "$name" > "SYNC/$editor_file"

  show_line 21 ''
  show_status "Synchronizing with $site — $msg_uploading"

  while [[ "$key" != ' ' ]]; do
    sync_is_complete || { status="$msg_nothing"; return; }

    if run_rsync 'SYNC/' "$remote/"; then
      mark='❚'
      show_status "Synchronizing with $site — $msg_uploading"
    else
      mark='+'
      show_status "$error"
    fi

    (( count == 70 )) && { count=0; show_line 21 ''; }
    count=$(( count + 1 ))
    printf '\e[21;%dH%s' $(( count + 4 )) "$mark"

    key=''
    IFS='' read -r -s -t "$interval" -n 1 key
    # 1 means the window is gone; more than 128 means nothing was typed
    (( $? == 1 )) && [[ ! -t 0 ]] && exit 1
  done

  status="$msg_uploaded"
}
##
#———————————————————————————————————————— connect
#
#   asks for the password until the server accepts it, then saves it
#   fails only if the server can't be reached; also sets editor

connect(){
  local message=''

  while true; do
    [[ -n "$pass" ]] || pass="$(saved_password)"
    [[ -n "$pass" ]] || type_password "$message"

    show_status "$msg_connecting"
    fetch_editor && break

    if [[ "$error" != *'auth failed'* ]]; then
      status="$msg_failed: $error"
      return 1
    fi
    pass=''
    connected=''
    forget_password
    message="$msg_password"
  done

  [[ -n "$unsaved" ]] && save_password
  [[ -n "$connected" ]] || { connected=1; show_screen; }
  return 0
}
##
#———————————————————————————————————————— fetch_editor
#
#   sets editor to the last person who changed the site, or to '' if unknown
#   fetched into a temporary folder, so the SYNC folder isn't touched

fetch_editor(){
  local folder code

  editor=''
  folder="$(mktemp -d)" || return 1
  run_rsync "$remote/$editor_file" "$folder/editor"
  code=$?
  [[ -f "$folder/editor" ]] && editor="$(LC_ALL=C tr -d '\000-\037' < "$folder/editor")"
  rm -rf "$folder"

  # 23: connected, but the file isn't there
  (( code == 0 || code == 23 ))
}
##
#———————————————————————————————————————— retry_or_quit

retry_or_quit(){
  show_screen
  show_status "$status"
  ask "$ask_retry"
  [[ "$REPLY" == "$key_quit" ]] && close_window
  status=''
}
##
#———————————————————————————————————————— load_name
#
#   from the name file, or by asking

load_name(){
  [[ -f "$name_file" ]] && name="$(< "$name_file")"
  [[ -n "$name" ]] || change_name
}
##
#———————————————————————————————————————— change_name

change_name(){
  local valid='^[a-zA-Z. -]{2,30}$' answer

  while true; do
    show_line 21 "$bold$ask_name$none ______________________________"
    printf '\e[30D'
    read -r answer || exit 1
    [[ "$answer" =~ $valid && "$answer" =~ [a-zA-Z] ]] && break
    show_status "$warn_name"
  done

  name="$(capitalize "$answer")"
  echo "$name" > "$name_file"
  show_screen
}
##

#:::::::::::::::::::::::::::::::::::::::: password
#
#   stored in the Keychain under the site's address (visible in Keychain Access)

#———————————————————————————————————————— type_password([message])

type_password(){
  while [[ -z "$pass" ]]; do
    show_screen
    show_status "${1:-}"
    show_line 21 "$bold$ask_password:$none "
    IFS='' read -r -s pass || exit 1
  done
  unsaved=1
  show_line 21 ''
}
##
#———————————————————————————————————————— saved_password

saved_password(){
  security find-generic-password -s "$site" -a "$user" -w 2> /dev/null
}
##
#———————————————————————————————————————— save_password
#
#   security -i takes its command from stdin, so the password isn't visible in ps

save_password(){
  local escaped="${pass//\\/\\\\}"
  escaped="${escaped//\"/\\\"}"
  printf 'add-generic-password -U -s "%s" -a "%s" -w "%s"\n' "$site" "$user" "$escaped" |
    security -i &> /dev/null
  unsaved=''
}
##
#———————————————————————————————————————— forget_password

forget_password(){
  security delete-generic-password -s "$site" -a "$user" &> /dev/null
}
##

#:::::::::::::::::::::::::::::::::::::::: rsync

#———————————————————————————————————————— find_rsync
#
#   sets rsync to Homebrew's (Apple silicon, then Intel), since the one in
#   macOS can't talk to an rsync server; a path in RSYNC takes precedence

find_rsync(){
  local path
  for path in "${RSYNC:-}" /opt/homebrew/bin/rsync /usr/local/bin/rsync; do
    if [[ -n "$path" && -x "$path" ]]; then
      rsync="$path"
      return
    fi
  done
  fail 'rsync is missing. Install it with: brew install rsync'
}
##
#———————————————————————————————————————— run_rsync(from, to)
#
#   the password goes through the environment, so it isn't visible in ps;
#   sets error to rsync's first complaint

run_rsync(){
  local code
  error="$(RSYNC_PASSWORD="$pass" "$rsync" -azq --delete --contimeout=15 --timeout=60 \
    "${exclusions[@]}" "$1" "$2" 2>&1 < /dev/null)"
  code=$?
  error="${error%%$'\n'*}"
  error="${error:0:45}"
  return $code
}
##
#———————————————————————————————————————— sync_is_complete

sync_is_complete(){
  local folder count=0
  for folder in SYNC/SYSTEM/*/; do
    [[ -d "$folder" ]] && count=$(( count + 1 ))
  done
  (( count >= min_folders ))
}
##

#:::::::::::::::::::::::::::::::::::::::: screen
#
#   the layout is fixed: site on lines 14-16, instructions on 18-19,
#   questions on 21, and the status on 23, over a bar

#———————————————————————————————————————— show_screen

show_screen(){
  printf '\e[2J'
  show_line  5 "$bold$intro_1$none"
  show_line  7 "$intro_2"
  show_line 11 "$bar"
  show_line 13 "Pwika Sync V$version"
  show_line 14 "$bold$label_site $site$none"
  show_line 15 "$bold$label_user $user$none"
  show_line 16 "$bold$label_name $name$none"
  if [[ -n "$connected" ]]; then
    show_line 18 "$label_up $word_up"
    show_line 19 "$label_down $word_down"
  fi
  show_status
}
##
#———————————————————————————————————————— show_line(row, text)

show_line(){
  printf '\e[%d;1H\e[K    %s' "$1" "$2"
}
##
#———————————————————————————————————————— show_status([text])

show_status(){
  show_line 23 "$bar"
  [[ -n "${1:-}" ]] && printf '\e[23;6H %s%s%s ' "$bold" "$1" "$none"
}
##
#———————————————————————————————————————— ask(question)
#
#   sets REPLY to the key pressed, in upper case

ask(){
  show_line 21 "$1: ___"
  printf '\e[2D'
  IFS='' read -r -n 1 REPLY || exit 1
  REPLY="$(tr a-z A-Z <<< "$REPLY")"
}
##
#———————————————————————————————————————— confirm(question)

confirm(){
  ask "$bold$1 ($key_yes/$key_no)$none"
  [[ "$REPLY" == "$key_yes" ]]
}
##

#:::::::::::::::::::::::::::::::::::::::: helpers

#———————————————————————————————————————— check_settings

check_settings(){
  [[ "$site" != 'example.pwika.com' && -n "$site" && -n "$user" ]] ||
    fail 'fill in site and user at the top of the script'
}
##
#———————————————————————————————————————— capitalize(words)
#
#   JEAN-philippe smith -> Jean-Philippe Smith

capitalize(){
  awk '{
    start = 1
    for (i = 1; i <= length($0); i++) {
      c = substr($0, i, 1)
      printf "%s", start ? toupper(c) : tolower(c)
      start = (c == " " || c == "-")
    }
  }' <<< "$1"
}
##
#———————————————————————————————————————— close_window
#
#   closes the script's own Terminal window, recognized by its tty

close_window(){
  local tty
  printf '\e[2J\e[H'
  if [[ "${TERM_PROGRAM:-}" == 'Apple_Terminal' ]] && tty="$(tty)"; then
    osascript -e "tell application \"Terminal\" to close (every window whose tty of selected tab is \"$tty\")" &> /dev/null &
  fi
  exit 0
}
##
#———————————————————————————————————————— fail(message)

fail(){
  echo "pwika-sync.sh: $1" >&2
  exit 1
}
##

#:::::::::::::::::::::::::::::::::::::::: fin

main "$@"

