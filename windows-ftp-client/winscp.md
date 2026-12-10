# Syncing on Windows with WinSCP

On a Mac, Pwika Sync keeps the `SYNC` folder on your computer and the `SYNC` folder on your website's server identical. On Windows the same job is done by [WinSCP](https://winscp.net), a free file-transfer program.

You'll need the **Connect ID** and **Sync password** from your Pwika email.

## A Typical Design Session

Once everything below is set up, a session looks like this:

1. double-click your website's shortcut on the desktop
2. type **Ctrl-S**, then **OK**, to download any changes (if someone else might have worked on the site)
3. type **Ctrl-U**, then **Start**: from now on, every page you save in Illustrator is uploaded automatically

When you're done, click **Stop**, then **Close**, and quit WinSCP.

## 1. Install WinSCP

- download WinSCP from [winscp.net](https://winscp.net/eng/download.php): the big green **Download WinSCP** button (watch out for the ads around it)
- when installing, choose **Typical installation** and the **Commander** interface

In File Explorer, create a folder for your website, for example `Documents\example.com`.

## 2. Connect to Your Website

Open WinSCP. In the **Login** window, enter:

- **File protocol:** SFTP
- **Host name:** your website's address (example.com)
- **User name:** your Connect ID
- **Password:** your Sync password

![The WinSCP login window](images/1-new-site-config.jpg)

Click **Login**. When asked "**Continue connecting to an unknown server?**", click **Accept**.

## 3. Download Your Website

You now see your computer in the left pane and your website in the right pane.

1. in the **left pane**, go into the folder you created in step 1 (double-click a folder to enter it)
2. drag **`SYNC`** from the right pane to the left pane, and click **OK**

Then double-click `SYNC` in **both** panes to enter it. The left pane should end in `example.com\SYNC\`, and the right pane should show `/SYNC/`:

![WinSCP with your computer on the left and the website on the right](images/3-initial-view-1.jpg)

Both sides must always end in `SYNC`. With Pwika, you never need to navigate anywhere else in WinSCP.

*The screenshots come from an older version: wherever they show `sync` in lowercase or `/home/example/sync`, yours will say `SYNC` and `/SYNC`.*

## 4. Save the Site, with a Desktop Shortcut

1. menu **Tabs › Save Session as Site…**
   - name it after your website (example.com)
   - check **Save password** and **Create desktop shortcut**
2. type **Ctrl-N** to open the Site Manager, select your site, click **Edit**, then **Advanced**
3. under **Environment › Directories**:
   - **Remote directory:** `/SYNC`
   - **Local directory:** the `SYNC` folder from step 3, for example `C:\Users\you\Documents\example.com\SYNC`
   - uncheck **Remember last used directory**, so WinSCP always opens in the right place
4. click **OK**, **Save**, then **Close**

![The Directories settings of a saved site](images/5-choose-directories-1.jpg)

## 5. Set Up the Two Kinds of Sync

### Downloading: Ctrl-S

Type **Ctrl-S** (Synchronize). Check that both directories end in `SYNC`, then choose:

- **Direction:** Local
- **Mode:** Mirror files
- check only **Delete files**, **File size** and **Use same options next time**

Click **OK** to download.

### Uploading While You Work: Ctrl-U

Type **Ctrl-U** (Commands › Keep Remote Directory up to Date…), then check:

- on the left: **Delete files**, **Update subdirectories**, **Continue on error**, **Use same options next time**
- on the right: only **Synchronize on start**

![The Keep Remote Directory up to Date window](images/6-cmd-u-options-1.jpg)

Click **Start**. Every page saved in Illustrator (the `.ai` file and its SVG) is now uploaded as soon as it's saved. Click **Stop** to end the session:

![The Stop button during uploading](images/7-click-stop-1.jpg)

## 6. Tidy Up

- the WinSCP interface is very cluttered: to simplify it, uncheck everything under **Options › Toolbars**, **Options › Left Panel** and **Options › Right Panel**, keeping only **Tabs**
- quit WinSCP, click **Yes** (close without saving) and check **Never ask me again**
- delete WinSCP's own desktop shortcut, keeping only the one for your website; you can right-click it and choose **Pin to taskbar**

## Installing the Fonts

1. go to `SYNC\SYSTEM\Fonts\TTF & OTF`
2. select everything and copy (Ctrl-C)
3. go to `C:\Windows\Fonts` and paste (Ctrl-V)
4. restart Illustrator

## If WinSCP Warns of a "Potential Security Breach"

When your website moves to a new server, the server's key fingerprint changes, and WinSCP shows this warning:

![The Potential Security Breach warning](images/winscp-hostkey.jpg)

If you were told your website was moving, click **Update** and continue working normally.

## Uninstalling WinSCP

To remove your saved passwords before uninstalling: Ctrl-N to open the Site Manager, then **Tools › Cleanup…**.

The full user guide is in the [Pwika wiki](https://github.com/acswift/pwika/wiki).
