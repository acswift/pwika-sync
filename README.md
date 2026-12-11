![Pwika: SVG-based websites built in Adobe Illustrator](images/github_banner.png)

# Pwika Sync

A Pwika website is a folder called `SYNC`: the designer works on it in Illustrator on their own computer, and the server turns it into the live site. This repo holds the three ways to keep the two copies of `SYNC` identical:

| | for | how |
|---|---|---|
| [mac-sync-app/](mac-sync-app/) | Mac users | **Pwika Sync**, a macOS app: one button to download, one to upload |
| [windows-ftp-client/](windows-ftp-client/winscp.md) | Windows users | **WinSCP**, set up to mirror the folder while you work |
| [mac-terminal-script/](mac-terminal-script/) | Mac users at ease in Terminal | `pwika-sync.command`, a small interactive script (needs `brew install rsync`) |

All three talk to the same server, set up by [pwika-server](https://github.com/acswift/pwika-server), with the login that [pwika-admin](https://github.com/acswift/pwika-admin) emails to each new client. Some people use more than one: a designer on a Mac and a colleague on Windows can work on the same site.

## The Mac App

![Pwika Sync's main window, with one site selected](images/sync_main.png)

**Pwika Sync** is a small app written in Swift and AppKit, in English and French. It keeps a list of sites, warns when someone else changed the site last, and runs its own copy of rsync for the actual transfer.

[How to install it, use it and build it](mac-sync-app/README.md)

## What's Inside

```text
mac-sync-app/
├── PwikaSync/              the app's source
│   └── Utility/Rsync/      rsync binary, scripts, and the Swift code that runs them
├── PwikaSync.xcodeproj
├── swiftgen.yml
└── design/                 Illustrator files for the icons and interface
windows-ftp-client/
├── winscp.md               the WinSCP guide
└── images/
mac-terminal-script/
└── pwika-sync.command
docs/
└── releasing.md            signing, notarizing and publishing a new version
```

## Questions and Bugs

Found a bug? Please [open an issue](https://github.com/acswift/pwika-sync/issues).

## License

[MIT](LICENSE), except the bundled `rsync` binary (`mac-sync-app/PwikaSync/Utility/Rsync/Binaries/`): it's [rsync 3.2.7](https://download.samba.org/pub/rsync/src/rsync-3.2.7.tar.gz), unmodified, under the [GNU GPL v3](https://www.gnu.org/licenses/gpl-3.0.html), and its source is at [rsync.samba.org](https://rsync.samba.org).

## Author

Made by [Andrew Swift](https://github.com/acswift), a full-stack developer in Toulouse — [LinkedIn](https://www.linkedin.com/in/andrew-swift-89415014b/)
