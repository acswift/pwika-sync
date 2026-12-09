
<!-- vim: set foldmethod=marker fmr=###,--- :-->

# Syncing on Windows with WinSCP

On a Mac, Pwika Sync keeps the `SYNC` folder on your computer and the `SYNC` folder on your website's server identical. On Windows the same job is done by [WinSCP](https://winscp.net), a free file-transfer program.

This page gathers the WinSCP steps from the user guide in the [Pwika wiki](https://github.com/acswift/pwika/wiki), where the full pages live:

- [PC – Installing Pwika](https://github.com/acswift/pwika/wiki/PC-%E2%80%93-Installing-Pwika)
- [PC – Downloading Your Website](https://github.com/acswift/pwika/wiki/PC-%E2%80%93-Downloading-Your-Website)
- [PC – Changing the Text on a Page](https://github.com/acswift/pwika/wiki/PC-%E2%80%93-Changing-the-Text-on-a-Page)
- [WinSCP Host Key Warning](https://github.com/acswift/pwika/wiki/WinSCP-Host-Key-Warning)

---
### 1. Install WinSCP

- download WinSCP from [winscp.net](https://winscp.net/eng/download.php) (watch out for the ads)
- install it normally

---
### 2. Connect to Your Website

Open WinSCP and enter the information from your **Pwika email**:

![](images/1-new-site-config.jpg)

**Click the arrow** to the right of the **Save ▼** button and choose **Set Defaults**:

![](images/2-save-set-defaults.jpg)

Click the **green Login button** to connect to your site:

- choose **Yes** when asked "**Continue connecting to an unknown server?**"

You should now see **your documents** in the left pane and **your website files** in the right pane:

![](images/3-initial-view-1.jpg)

*Note: `SYNC` must be uppercase even though it is lowercase in the image.*

---
### 3. Download Your Website Files

In the **left pane**, navigate to where you'd like to keep your website, then:

- create a folder (F7) with the **name of the website** (example.com)
- create a folder inside it called **`SYNC`**
- double-click until you are **inside the `SYNC` folder**

**Select everything** in the right pane except the "..", and **drag it to the left pane**:

![](images/4-copy-all-1.jpg)

*The ".." is not a real folder — it's a shortcut to the parent folder.*

---
### 4. Save the Configuration

Type Ctrl-N to bring up the Login window, then:

- **select** your website
- click the **Advanced ▼** button
- in the left column choose **Directories**

Fill out the directories as follows:

- **Remote:** `/home/example/SYNC`, replacing "example" with your Connect ID
- **Local:** click **…** and navigate to the `SYNC` folder from step 3
- check **Synchronize browsing**
- click **OK**

![](images/5-choose-directories-1.jpg)

---
### 5. Keep Your Website Up to Date While You Work

Go to menu **Commands › Keep Remote Directory up to Date…** (Ctrl-U).

The first time, choose **these options**:

![](images/6-cmd-u-options-1.jpg)

Click **Start**. From now on, every page saved with Pwika Tools in Illustrator (the `.ai` file and its SVG) is uploaded automatically.

To end the design session, **click Stop** and quit WinSCP:

![](images/7-click-stop-1.jpg)

#### Simplifying the Interface

The WinSCP interface is very cluttered. To simplify it, **uncheck everything** under:

- Options › Toolbars
- Options › Left Panel
- Options › Right Panel

Only **Tabs** should stay checked.

---
### If WinSCP Warns of a "Potential Security Breach"

When your website moves to a new server, the server's SSH key fingerprint changes, and WinSCP shows this warning:

![](images/winscp-hostkey.jpg)

If you were told your website was moving, click **Update** and continue working normally.
