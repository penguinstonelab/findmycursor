# FindMyCursor

Lost your cursor on a big screen or across monitors? **Tap Control twice.** FindMyCursor flashes
neon sonar rings around your mouse pointer, on whichever display it's on.

- Lives in the menu bar (scope icon), no Dock icon, no window.
- Trigger: tap **Control** twice quickly (left or right). It ignores Control used as part of a shortcut.
- Menu: **Test Ping**, ring size (**Standard** / **Large** / **Extra Large** / **Stupid Extra Large** / **Mega Stupid Extra Large** / **Ultra Mega Stupid Extra Large**), **Launch at Login**, **Quit**.
- One small universal app (Apple Silicon + Intel), macOS 13 Ventura or later.

## Install

1. Download `FindMyCursor-x.y.z.dmg` from [Releases](../../releases).
2. Open it and drag **FindMyCursor** onto **Applications**.
3. Open FindMyCursor from Applications.

**"Apple could not verify…" warning:** this build is not notarized yet, so macOS shows **"FindMyCursor" Not Opened**.
Click **Done** (not **Move to Trash**), then open **System Settings → Privacy & Security**, scroll down and click
**Open Anyway** next to FindMyCursor, and confirm **Open Anyway** again. Or, in Terminal:

```bash
xattr -dr com.apple.quarantine /Applications/FindMyCursor.app
```

**Input Monitoring:** on first launch macOS asks to let FindMyCursor monitor input. Turn it on in
**System Settings → Privacy & Security → Input Monitoring**. FindMyCursor only checks the timing of the
Control key. It never records, stores or sends what you type, and it has no network code at all.
The whole app is one file: [`Sources/main.swift`](Sources/main.swift).

## Build from source

Needs a Mac with the Xcode Command Line Tools (`xcode-select --install`). No Xcode project.

```bash
make test      # detector timing tests
make build     # build/FindMyCursor.app and build/FindMyCursor-<version>.dmg
make install   # build, copy to /Applications, launch
```

Releases: bump `VERSION`, then push a tag `vX.Y.Z`. GitHub Actions builds the DMG and attaches it to a release.

## License

MIT, see [LICENSE](LICENSE). A [Penguinstone](https://penguinstone.com) project.
