#!/usr/bin/env bash

# vim: set foldmethod=marker fmr=\#—,\#\# :

#:::::::::::::::::::::::::::::::::::::::: pwika-sync.sh
#
#   Keeps a Pwika website's SYNC folder identical to the copy on the server.
#
#   Setup:  1. Install rsync with Homebrew: brew install rsync
#           2. Fill in SITE and CONNECT_ID below, from the welcome email.
#           3. Put this script in the project folder, next to SYNC.
#              (The first download creates SYNC if it isn't there.)
#
#   Usage:  ./pwika-sync.sh
#
#   Written for bash 3.2, the version included with macOS.

SITE='example.pwika.com'
CONNECT_ID='example'

#———————————————————————————————————————— settings

VERSION='1.2.0'
UPLOAD_INTERVAL=5           # seconds between uploads
MIN_FOLDERS=6               # a complete site has at least this many in SYNC/SYSTEM

REMOTE="$CONNECT_ID@$SITE::$CONNECT_ID/SYNC"
NAME_FILE='.name'

# These must match Pwika Sync, so that both can be used on the same site.
EDITOR_FILE='SYSTEM/Synchronization/Last Modified.txt'
EXCLUSIONS=(
  --exclude '.DS_Store'
  --exclude '.swp'
  --exclude '.git'
  --exclude '.command'
  --exclude '.pwd'
  --exclude 'Sync Log.txt'
)
##
#———————————————————————————————————————— keys

KEY_UPLOAD='U'
KEY_DOWNLOAD='D'
KEY_NAME='N'
KEY_QUIT='Q'
KEY_YES='Y'
KEY_NO='N'
##
#———————————————————————————————————————— screen layout

ROW_TITLE=3
ROW_INTRO=5
ROW_RULE=8
ROW_SITE=10
ROW_MENU=14
ROW_PROMPT=17
ROW_STATUS=19
ROW_END=21

PROGRESS_WIDTH=70           # upload marks per line
MAX_ERROR=45                # characters of an error that fit in the status line

BOLD=$'\e[1m'
PLAIN=$'\e[0m'
RULE='———————————————————————————————————————————————————————————————————————————'
##
#———————————————————————————————————————— text

TEXT_TITLE="Pwika Sync $VERSION"
TEXT_INTRO_1='The folder SYNC contains your website.'
TEXT_INTRO_2='Download to get the latest version, upload while you work.'
TEXT_SITE="website: $SITE"
TEXT_USER="   user: $CONNECT_ID"
TEXT_NAME='   name:'
TEXT_UPLOAD="your computer -> site: $BOLD$KEY_UPLOAD${PLAIN}pload"
TEXT_DOWNLOAD="your computer <- site: $BOLD$KEY_DOWNLOAD${PLAIN}ownload"

ASK_COMMAND="Choose an option ($BOLD$KEY_QUIT$PLAIN to quit)"
ASK_RETRY="Press return to try again ($BOLD$KEY_QUIT$PLAIN to quit)"
ASK_NAME='What is your first name?'
ASK_PASSWORD="Password for $CONNECT_ID:"
ASK_REPLACE_LOCAL='Overwrite files on your computer?'
ASK_REPLACE_SITE='Overwrite website files?'

WARN_REPLACE_LOCAL='This will replace folder "SYNC" on your computer'
WARN_EDITOR='Site was last modified by'
WARN_UPDATED='The site has been updated: download before uploading'
WARN_NAME='2-30 letters, dash, period & space — no accents'
WARN_PASSWORD='Wrong user or password: try again, or control-C to quit'

STATUS_CONNECTING="Connecting to $SITE..."
STATUS_DOWNLOADING="Downloading from $SITE — please wait..."
STATUS_WAIT='Do not close this window'
STATUS_DOWNLOADED='Download complete'
STATUS_UPLOADING="Synchronizing with $SITE — press space to stop"
STATUS_UPLOADED='Uploading stopped'
STATUS_CANCELED='Canceled'
STATUS_INVALID="Invalid choice — press $KEY_QUIT to close"
STATUS_NOTHING='Nothing to upload: the SYNC folder is missing or incomplete'
STATUS_FAILED='Synchronization failed:'
##
#———————————————————————————————————————— state

rsync=''                    # path to the rsync program
password=''                 # the site's password, once known
password_is_new=''          # 1 if it was typed, and isn't in the Keychain yet
connected=''                # 1 once the server has accepted the password
name=''                     # the person using this script
editor=''                   # the last person to change the site
error=''                    # what rsync said, if it failed
status=''                   # message for the next time the menu is shown
##

#:::::::::::::::::::::::::::::::::::::::: functionality
#
#   main() is called at the end of the file, since bash needs to have read
#   a function before calling it.

main(){
  # SYNC is next to this script, wherever it's run from.
  cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

  check_settings
  find_rsync
  trap restore_terminal EXIT

  load_name
  until connect; do
    retry_or_quit
  done

  while true; do
    show_screen
    show_status "$status"
    status=''
    ask "$ASK_COMMAND"

    case "$REPLY" in
      "$KEY_UPLOAD")    upload ;;
      "$KEY_DOWNLOAD")  download ;;
      "$KEY_NAME")      change_name ;;
      "$KEY_QUIT")      quit ;;
      *)                status="$STATUS_INVALID" ;;
    esac
  done
}
##

#:::::::::::::::::::::::::::::::::::::::: main functions

#———————————————————————————————————————— connect
#
#   Contacts the server, asking for the password until it's accepted.
#   Fails only if the server can't be reached. Also updates editor.

connect(){
  local warning=''

  while true; do
    [[ -n "$password" ]] || password="$(saved_password)"
    [[ -n "$password" ]] || ask_password "$warning"

    show_status "$STATUS_CONNECTING"
    fetch_editor && break

    if [[ "$error" != *'auth failed'* ]]; then
      status="$STATUS_FAILED $error"
      return 1
    fi

    password=''
    connected=''
    forget_password
    warning="$WARN_PASSWORD"
  done

  if [[ -n "$password_is_new" ]]; then
    save_password
  fi

  connected=1
  show_screen
}
##
#———————————————————————————————————————— download
#
#   Replaces the local files with the site's, after asking.

download(){
  connect || return

  if has_local_files; then
    if edited_by_someone_else; then
      show_status "$WARN_EDITOR $editor"
    else
      show_status "$WARN_REPLACE_LOCAL"
    fi

    if ! confirm "$ASK_REPLACE_LOCAL"; then
      status="$STATUS_CANCELED"
      return
    fi
  fi

  show_line "$ROW_PROMPT" "$BOLD$STATUS_DOWNLOADING$PLAIN"
  show_status "$STATUS_WAIT"

  if run_rsync "$REMOTE/" 'SYNC/'; then
    status="$STATUS_DOWNLOADED"
  else
    status="$STATUS_FAILED $error"
  fi
}
##
#———————————————————————————————————————— upload
#
#   Uploads every few seconds, until the space bar is pressed.

upload(){
  local key='' mark count=0

  if ! has_complete_site; then
    status="$STATUS_NOTHING"
    return
  fi

  connect || return

  if ! confirm_upload; then
    status="$STATUS_CANCELED"
    return
  fi

  save_editor
  show_line "$ROW_PROMPT" ''
  show_status "$STATUS_UPLOADING"

  while [[ "$key" != ' ' ]]; do

    # rsync --delete would empty the site if SYNC were moved or deleted.
    if ! has_complete_site; then
      status="$STATUS_NOTHING"
      return
    fi

    if run_rsync 'SYNC/' "$REMOTE/"; then
      mark='❚'
      show_status "$STATUS_UPLOADING"
    else
      mark='+'
      show_status "$error"
    fi

    if (( count == PROGRESS_WIDTH )); then
      count=0
      show_line "$ROW_PROMPT" ''
    fi
    count=$(( count + 1 ))
    printf '\e[%d;%dH%s' "$ROW_PROMPT" $(( count + 4 )) "$mark"

    # Without a terminal there's no space bar, and no pause between uploads.
    [[ -t 0 ]] || exit 1
    key=''
    IFS='' read -r -s -t "$UPLOAD_INTERVAL" -n 1 key
  done

  status="$STATUS_UPLOADED"
}
##
#———————————————————————————————————————— confirm_upload
#
#   Asks only if the upload would replace someone else's work.

confirm_upload(){
  edited_by_someone_else || return 0

  case "$editor" in
    *[Cc]reated*)  return 0 ;;
    *[Uu]pdated*)  show_status "$WARN_UPDATED" ;;
    *)             show_status "$WARN_EDITOR $editor" ;;
  esac

  confirm "$ASK_REPLACE_SITE"
}
##
#———————————————————————————————————————— retry_or_quit

retry_or_quit(){
  show_screen
  show_status "$status"
  status=''
  ask "$ASK_RETRY"

  if [[ "$REPLY" == "$KEY_QUIT" ]]; then
    quit
  fi
}
##
#———————————————————————————————————————— quit
#
#   Closes the Terminal window this script is in, recognized by its tty.

quit(){
  local tty

  if [[ "${TERM_PROGRAM:-}" == 'Apple_Terminal' ]] && tty="$(tty)"; then
    osascript -e "tell application \"Terminal\" to close (every window whose tty of selected tab is \"$tty\")" &> /dev/null &
  fi

  printf '\e[2J'
  exit 0
}
##

#:::::::::::::::::::::::::::::::::::::::: name and last editor

#———————————————————————————————————————— load_name

load_name(){
  if [[ -f "$NAME_FILE" ]]; then
    name="$(< "$NAME_FILE")"
  fi

  if [[ -z "$name" ]]; then
    change_name
  fi
}
##
#———————————————————————————————————————— change_name

change_name(){
  local answer valid='^[a-zA-Z. -]{2,30}$'

  show_screen

  while true; do
    show_line "$ROW_PROMPT" "$BOLD$ASK_NAME$PLAIN ______________________________"
    printf '\e[30D'
    read -r answer || exit 1

    if [[ "$answer" =~ $valid && "$answer" == *[a-zA-Z]* ]]; then
      break
    fi
    show_status "$WARN_NAME"
  done

  name="$(capitalize "$answer")"
  echo "$name" > "$NAME_FILE"
}
##
#———————————————————————————————————————— fetch_editor
#
#   Sets editor to the last person who changed the site, or '' if unknown.
#   Fails if the server can't be reached or refuses the password.

fetch_editor(){
  local folder code

  editor=''
  folder="$(mktemp -d)" || return 1

  run_rsync "$REMOTE/$EDITOR_FILE" "$folder/editor"
  code=$?

  # Control characters could disturb the screen.
  if [[ -f "$folder/editor" ]]; then
    editor="$(LC_ALL=C tr -d '\000-\037' < "$folder/editor")"
  fi
  rm -rf "$folder"

  # 23 means that the connection worked, but the file doesn't exist.
  (( code == 0 || code == 23 ))
}
##
#———————————————————————————————————————— save_editor

save_editor(){
  mkdir -p "SYNC/${EDITOR_FILE%/*}"
  printf '%s' "$name" > "SYNC/$EDITOR_FILE"
}
##
#———————————————————————————————————————— edited_by_someone_else

edited_by_someone_else(){
  [[ -n "$editor" && "$editor" != "$name" ]]
}
##

#:::::::::::::::::::::::::::::::::::::::: password
#
#   Kept in the macOS Keychain, under the site's address.

#———————————————————————————————————————— ask_password([warning])

ask_password(){
  while [[ -z "$password" ]]; do
    show_screen
    show_status "${1:-}"
    show_line "$ROW_PROMPT" "$BOLD$ASK_PASSWORD$PLAIN "
    IFS='' read -r -s password || exit 1
  done

  password_is_new=1
  show_screen
}
##
#———————————————————————————————————————— saved_password

saved_password(){
  security find-generic-password -s "$SITE" -a "$CONNECT_ID" -w 2> /dev/null
}
##
#———————————————————————————————————————— save_password
#
#   "security -i" reads its command from standard input: as an argument,
#   the password would be visible to other programs.

save_password(){
  local escaped

  escaped="$(sed 's/[\\"]/\\&/g' <<< "$password")"
  printf 'add-generic-password -U -s "%s" -a "%s" -w "%s"\n' "$SITE" "$CONNECT_ID" "$escaped" |
    security -i &> /dev/null
  password_is_new=''
}
##
#———————————————————————————————————————— forget_password

forget_password(){
  security delete-generic-password -s "$SITE" -a "$CONNECT_ID" &> /dev/null
}
##

#:::::::::::::::::::::::::::::::::::::::: files

#———————————————————————————————————————— find_rsync
#
#   Homebrew's rsync, on Apple silicon or Intel: the one included with macOS
#   can't connect to the server. To use another, set RSYNC to its path.

find_rsync(){
  local path

  for path in "${RSYNC:-}" /opt/homebrew/bin/rsync /usr/local/bin/rsync; do
    if [[ -x "$path" ]]; then
      rsync="$path"
      return
    fi
  done

  fail 'rsync is missing. Install it with: brew install rsync'
}
##
#———————————————————————————————————————— run_rsync(from, to)
#
#   Makes the second folder identical to the first, or sets error.

run_rsync(){
  local code

  error="$(
    RSYNC_PASSWORD="$password" "$rsync" -azq --delete \
      --contimeout=15 --timeout=60 \
      "${EXCLUSIONS[@]}" "$1" "$2" 2>&1 < /dev/null
  )"
  code=$?

  error="${error%%$'\n'*}"
  error="${error:0:MAX_ERROR}"
  return "$code"
}
##
#———————————————————————————————————————— has_local_files

has_local_files(){
  [[ -n "$(ls SYNC 2> /dev/null)" ]]
}
##
#———————————————————————————————————————— has_complete_site

has_complete_site(){
  local folder count=0

  for folder in SYNC/SYSTEM/*/; do
    if [[ -d "$folder" ]]; then
      count=$(( count + 1 ))
    fi
  done

  (( count >= MIN_FOLDERS ))
}
##

#:::::::::::::::::::::::::::::::::::::::: screen

#———————————————————————————————————————— show_screen
#
#   The menu appears only once the server has accepted the password.

show_screen(){
  printf '\e[2J'
  show_line "$ROW_TITLE"           "$BOLD$TEXT_TITLE$PLAIN"
  show_line "$ROW_INTRO"           "$TEXT_INTRO_1"
  show_line "$(( ROW_INTRO + 1 ))" "$TEXT_INTRO_2"
  show_line "$ROW_RULE"            "$RULE"
  show_line "$ROW_SITE"            "$BOLD$TEXT_SITE$PLAIN"
  show_line "$(( ROW_SITE + 1 ))"  "$BOLD$TEXT_USER$PLAIN"
  show_line "$(( ROW_SITE + 2 ))"  "$BOLD$TEXT_NAME $name$PLAIN"

  if [[ -n "$connected" ]]; then
    show_line "$ROW_MENU"           "$TEXT_UPLOAD"
    show_line "$(( ROW_MENU + 1 ))" "$TEXT_DOWNLOAD"
  fi

  show_status
}
##
#———————————————————————————————————————— show_line(row, text)

show_line(){
  printf '\e[%d;1H\e[K    %s' "$1" "$2"
}
##
#———————————————————————————————————————— show_status([message])
#
#   Writes the message over a horizontal rule.

show_status(){
  show_line "$ROW_STATUS" "$RULE"

  if [[ -n "${1:-}" ]]; then
    printf '\e[%d;6H %s%s%s ' "$ROW_STATUS" "$BOLD" "$1" "$PLAIN"
  fi
}
##
#———————————————————————————————————————— ask(question)
#
#   Waits for a key, and sets REPLY to it in upper case.

ask(){
  show_line "$ROW_PROMPT" "$1: ___"
  printf '\e[2D'
  IFS='' read -r -n 1 REPLY || exit 1
  REPLY="$(tr '[:lower:]' '[:upper:]' <<< "$REPLY")"
}
##
#———————————————————————————————————————— confirm(question)

confirm(){
  ask "$BOLD$1 ($KEY_YES/$KEY_NO)$PLAIN"
  [[ "$REPLY" == "$KEY_YES" ]]
}
##
#———————————————————————————————————————— restore_terminal
#
#   Control-C at the password prompt would leave typing invisible.

restore_terminal(){
  stty sane 2> /dev/null
  printf '\e[%d;1H\n' "$ROW_END"
}
##

#:::::::::::::::::::::::::::::::::::::::: utility functions

#———————————————————————————————————————— check_settings

check_settings(){
  if [[ -z "$SITE" || -z "$CONNECT_ID" || "$SITE" == 'example.pwika.com' ]]; then
    fail 'fill in SITE and CONNECT_ID at the top of the script'
  fi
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
#———————————————————————————————————————— fail(message)

fail(){
  echo "pwika-sync.sh: $1" >&2
  exit 1
}
##

main "$@"

#:::::::::::::::::::::::::::::::::::::::: fin

