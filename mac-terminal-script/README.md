
<!-- vim: set foldmethod=marker fmr=###,--- :-->

![Pwika: SVG-based websites built in Adobe Illustrator][logo]

[logo]: ../images/github_banner.png "Pwika: SVG-based websites built in Adobe Illustrator"

### Pwika Sync in Terminal

`pwika-sync.command` keeps a website's `SYNC` folder identical to the copy on the server. It does the same job as the [Mac app](../mac-sync-app/), in a Terminal window.

---
### Setting Up

1. install rsync with [Homebrew](https://brew.sh) (the version included with macOS can't connect to a Pwika server):

   ```bash
   brew install rsync
   ```

2. copy `pwika-sync.command` into your project folder, the one that contains `SYNC`. For a new project, use an empty folder: the first download creates `SYNC`.

3. open `pwika-sync.command` in a text editor and fill in the two lines at the top, using the address and Connect ID in your welcome email:

   ```bash
   SITE='example.pwika.com'
   CONNECT_ID='example'
   ```

---
### Using It

Double-click `pwika-sync.command` in the Finder. It opens in a Terminal window.

If macOS refuses to open it, click **Done**, go to **System Settings → Privacy & Security**, then click **Open Anyway** next to its name. You should only have to do this once: macOS is cautious with downloaded scripts.

You can also start it from Terminal:

```bash
cd ~/Desktop/example.pwika.com
./pwika-sync.command
```

If Terminal answers `Permission denied`, or the Finder says that you don't have access privileges, make the script executable:

```bash
chmod +x pwika-sync.command
```

The first time, the script asks for your first name, to show other people who last worked on the site, then for [your password](#your-password). Once it has connected, press a key:

| key | what it does |
|---|---|
| **D** | downloads the site, replacing the files on your computer (it asks first) |
| **U** | uploads your files every few seconds while you work, until you press the space bar |
| **N** | changes your name |
| **Q** | quits |

---
### Your Password

The first time you run it, the script asks for the password in your welcome email. Type or paste it, then press Return. **Nothing appears as you type**, not even dots.

Once the server accepts it, the password is saved in the macOS Keychain and the script won't ask again. If it changes one day, the script asks for the new one.

The password is never written in the script, so you can share your copy.

---
### Finding the Saved Password

The password isn't in the Passwords app, which shows things like website logins and passkeys. It's an "application password" in your Mac's login keychain.

To check that it's there, without showing it, use your own address and Connect ID:

```bash
security find-generic-password -s example.pwika.com -a example
```

Terminal answers with a description of the entry, or `The specified item could not be found in the keychain`.

To see or delete the password, open the Keychain Access app and search for the site's address:

```bash
open -a "Keychain Access"
```

If you keep the password in the Passwords app too, the script can't read that copy: paste it when the script asks.

---
