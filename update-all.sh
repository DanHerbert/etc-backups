#!/bin/sh -e
SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)

if [ "$(id -u)" != 0 ]; then
    echo 'Script must be run as root'
    exit 1
fi

find "$SCRIPT_DIR" -maxdepth 1 -name 'etc-*' | \
while read -r repo_path; do
    if [ ! -e "$repo_path/HEAD" ]; then
        continue
    fi
    (
        export GIT_SSH_COMMAND='ssh -o BatchMode=yes'
        set -x
        cd "$repo_path"
        git fetch origin main:main
    )
done

(set -x; chown -R dan:dan "$SCRIPT_DIR"/etc-*)
