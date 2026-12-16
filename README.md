# Live Activity Demo

iOS 17.2+ Live Activity started, updated and ended by a backend over APNs, showing an image from a URL.

Live Activities can't use the network, so the app downloads the image into the App Group and `URLImage` reads it from there.

```bash
make open TEAM_ID=ABCDE12345
cp backend/.env.example backend/.env   # fill in your APNs key
make backend
make push-start
make push-update
make push-end
```

To change the bundle id, edit `bundleId` in `Project.swift`, the `run` target in the `Makefile` and `APNS_BUNDLE_ID` in `backend/.env`.
