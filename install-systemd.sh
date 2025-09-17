#!/bin/sh -e

if [ "$(id -u)" != 0 ]; then
    echo 'Script must be run as root'
    exit 1
fi

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
SYSD_DIR="/etc/systemd/system"

unit_types='service timer'

for unit_type in $unit_types; do
    source_path="$SCRIPT_DIR/systemd-timer/etc-backups.$unit_type"
    destination_path="$SYSD_DIR/etc-backups.$unit_type"
    if [ ! -e "$SYSD_DIR/etc-backups.$unit_type" ]; then
        (set -x; ln -s "$source_path" "$destination_path")
    fi
    if [ -e "$source_path.conf" ] && [ ! -e "$destination_path.d/environment.conf" ]; then
        mkdir -pv "$SYSD_DIR/etc-backups.$unit_type.d/"
        (set -x; ln -s "$source_path.conf" "$destination_path.d/environment.conf")
    fi
done

systemctl daemon-reload
systemctl enable --now etc-backups.timer
