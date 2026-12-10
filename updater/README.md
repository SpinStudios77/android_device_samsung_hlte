# Updater feed

`hlte.json` is the update list the ROM's Updater app reads, from
`https://raw.githubusercontent.com/SpinStudios77/android_device_samsung_hlte/lineage-23.2/updater/hlte.json`
(the URL is set in hlte-common's Updater overlay).

It uses the LineageOS download API format. The Updater offers an entry when it is newer than the
installed build (`datetime` > `ro.build.date.utc`), has the same Android SDK level or newer, and
its `type` matches `ro.lineage.releasetype` (UNOFFICIAL).

After publishing a GitHub release, add it with:

    updater/add-release.sh <the uploaded zip> <release tag> [asset name]

then commit and push `hlte.json`.
