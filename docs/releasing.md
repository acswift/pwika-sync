
<!-- vim: set foldmethod=marker fmr=###,--- :-->

# Releasing a New Version of Pwika Sync

Pwika Sync is distributed as a direct download, outside the Mac App Store. For macOS to open it without warnings, it has to be **signed** with a Developer ID certificate and **notarized**: uploaded to Apple, which checks it for malware and staples a ticket to it.

You need a paid Apple Developer account (the team is set in Xcode under **Signing & Capabilities**) and, once, a **Developer ID Application** certificate: Xcode › Settings › Accounts › your team › **Manage Certificates…** › **+**.

Certificates and keys stay in your Keychain: never commit them to the repo.

---
### 1. Merge and Set the Version

1. merge the work into `stable` through a pull request from `beta`
2. in Xcode, click the project at the top left, then each target (**Pwika Sync** and **Pwika Sync Beta**), **General** tab:
   - **Version** (`MARKETING_VERSION`): the version users see, for example `1.1.0`
   - **Build** (`CURRENT_PROJECT_VERSION`): a number that goes up with every build you send out
3. commit the change

---
### 2. Archive, Sign and Notarize

1. choose the **Pwika Sync** scheme, then **Product › Archive**
2. in the Organizer window that opens, click **Distribute App**
3. choose **Direct Distribution**: Xcode signs with your Developer ID and uploads the app for notarization
4. Apple usually answers within a few minutes; when the status says **Ready**, click **Export** to get the notarized `Pwika Sync.app`

To check the result in Terminal:

```bash
spctl --assess --verbose "Pwika Sync.app"    # should say: accepted, source=Notarized Developer ID
```

---
### 3. Publish

1. tag the release and create it on GitHub, with the zipped app attached:

```bash
git tag -a v1.1.0 -m "Pwika Sync 1.1.0"
git push origin v1.1.0
ditto -c -k --keepParent "Pwika Sync.app" "Pwika Sync 1.1.0.zip"
gh release create v1.1.0 "Pwika Sync 1.1.0.zip" --title "Pwika Sync 1.1.0" --notes-file notes.md
```

2. update the installer DMG, which also holds the Illustrator panel: the steps are in the `dmg/` folder of the private pwika-distribution repo
3. add the news message for the new version on msg.pwika.com: `sync/<version>/com.pwika.sync-en.txt` and `-fr.txt`

---
