#!/bin/bash
# add-release.sh - add a published GitHub release of the ROM to the Updater feed of its device
# (updater/<device>.json, e.g. hlte.json or hltekor.json). Run it after the release is published,
# then commit and push the feed file.
#
# Usage: updater/add-release.sh <rom zip> <release tag> [asset name]
#   rom zip     the exact zip that was uploaded to the release (its sha256 and size go in the feed)
#   release tag the GitHub release tag, e.g. lineage-23.2-beta3
#   asset name  the file name of the release asset, if it differs from the zip's name
# The device is read from the asset name (lineage-<version>-<date>-UNOFFICIAL-<device>.zip);
# set DEVICE=<codename> to override it.

set -eu

REPO_URL=https://github.com/SpinStudios77/android_device_samsung_hlte
FEED_DIR="$(dirname "$(readlink -f "$0")")"

# zip_meta - read one key from the OTA zip's META-INF/com/android/metadata.
# @param $1 zip path
# @param $2 key, e.g. post-timestamp
# @return prints the value (empty if the key is missing)
zip_meta() {
    unzip -p "$1" META-INF/com/android/metadata | sed -n "s/^$2=//p"
}

# asset_device - read the device codename from a ROM file name.
# @param $1 file name, e.g. lineage-23.2-20261216-UNOFFICIAL-hltekor.zip (a -HHMM suffix is allowed)
# @return prints the codename (empty if the name doesn't match)
asset_device() {
    echo "$1" | sed -n 's/^lineage-.*-UNOFFICIAL-\([a-z0-9]*\)[-.].*/\1/p'
}

# main - build the feed entry for the zip and put it first in <device>.json (replacing an entry with
# the same sha256, so running it twice is harmless; the file is created if it doesn't exist).
# @param $@ the script arguments (see Usage)
# @return 0 on success, prints the feed file and the new entry
main() {
    [ $# -ge 2 ] || { sed -n '6,12p' "$0"; exit 1; }
    local zip=$1 tag=$2 asset=${3:-$(basename "$1")}
    local version device feed
    version=$(basename "$zip" | sed -n 's/^lineage-\([0-9.]*\)-.*/\1/p')
    device=${DEVICE:-$(asset_device "$asset")}
    [ -n "$device" ] || { echo "can't tell the device from '$asset': set DEVICE=<codename>" >&2; exit 1; }
    feed="$FEED_DIR/$device.json"
    echo "feed: $feed"
    python3 - "$feed" <<PY
import json, sys
feed_path = sys.argv[1]
entry = {
    "datetime": int("$(zip_meta "$zip" post-timestamp)"),
    "files": [{
        "filename": "$asset",
        "os_patch_level": "$(zip_meta "$zip" post-security-patch-level)",
        "os_sdk_level": int("$(zip_meta "$zip" post-sdk-level)"),
        "sha256": "$(sha256sum "$zip" | cut -d' ' -f1)",
        "size": $(stat -c %s "$zip"),
        "url": "$REPO_URL/releases/download/$tag/$asset",
    }],
    "type": "unofficial",
    "version": "$version",
}
try:
    feed = json.load(open(feed_path))
except FileNotFoundError:
    feed = []
feed = [e for e in feed if e["files"][0]["sha256"] != entry["files"][0]["sha256"]]
feed.insert(0, entry)
with open(feed_path, "w") as f:
    json.dump(feed, f, indent=2)
    f.write("\n")
print(json.dumps(entry, indent=2))
PY
}

main "$@"
