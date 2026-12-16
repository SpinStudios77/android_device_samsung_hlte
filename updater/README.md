# Updater feed

`<device>.json` (`hlte.json`, `hltekor.json`) is the update list the ROM's Updater app reads, from
`https://raw.githubusercontent.com/SpinStudios77/android_device_samsung_hlte/lineage-23.2/updater/{device}.json`
(the URL is set in hlte-common's Updater overlay; `{device}` is `ro.lineage.device`). Every Note 3
model reads its own file, so it is only offered builds for that model.

It uses the LineageOS download API format. The Updater offers an entry when it is newer than the
installed build (`datetime` > `ro.build.date.utc`), has the same Android SDK level or newer, and
its `type` matches `ro.lineage.releasetype` (UNOFFICIAL).

After publishing a GitHub release, add each zip with:

    updater/add-release.sh <the uploaded zip> <release tag> [asset name]

(the device is read from the asset name, or set `DEVICE=<codename>`), then commit and push the
feed files.
