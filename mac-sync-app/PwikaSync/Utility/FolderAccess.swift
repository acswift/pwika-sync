//
//  FolderSelection.swift
//  PwikaSync
//
//  Created by Rajesh Ramachandrakurup on 6/2/21.
//

import Cocoa

/// A folder, with the bookmark that lets the sandboxed app open it again after a relaunch.
struct ProjectFolder {
    let url: URL
    let bookmark: Data
}

class FolderAccess {

    /// The site's folder. If permission to open it was lost, asks for it again,
    /// and only accepts the folder the site already uses.
    static func url(for connection: SiteConnection) -> URL? {
        if let url = resolve(uuid: connection.uuid) { return url }

        guard let folder = choose(), folder.url.path == connection.localPath else { return nil }
        save(folder.bookmark, uuid: connection.uuid)
        return folder.url
    }

    /// The site's folder if the app can still open it, without asking.
    static func saved(for connection: SiteConnection) -> ProjectFolder? {
        guard let url = resolve(uuid: connection.uuid),
              url.path == connection.localPath,
              let bookmark = bookmark(uuid: connection.uuid) else { return nil }
        return ProjectFolder(url: url, bookmark: bookmark)
    }

    /// Asks for a folder, and returns nil if the user cancels. Saves nothing.
    static func choose() -> ProjectFolder? {
        let panel = makePanel()
        guard panel.runModal() == .OK, let url = panel.url, let bookmark = makeBookmark(url) else { return nil }
        return ProjectFolder(url: url, bookmark: bookmark)
    }

    static func bookmark(uuid: String) -> Data? {
        Storage.value(key: key(uuid))
    }

    static func save(_ bookmark: Data, uuid: String) {
        Storage.save(bookmark, key: key(uuid))
    }

}

private extension FolderAccess {

    static func key(_ uuid: String) -> String { "bookmarkData-\(uuid)" }

    static func resolve(uuid: String) -> URL? {
        guard let data = bookmark(uuid: uuid) else { return nil }
        do {
            var isStale = false
            let url = try URL(resolvingBookmarkData: data, options: .withSecurityScope, relativeTo: nil, bookmarkDataIsStale: &isStale)

            if isStale, let fresh = makeBookmark(url) {
                save(fresh, uuid: uuid)
            }
            return url
        } catch {
            print("Error resolving bookmark:", error)
            return nil
        }
    }

    static func makeBookmark(_ url: URL) -> Data? {
        do {
            return try url.bookmarkData(options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil)
        } catch {
            print("Failed to make bookmark for \(url)", error)
            return nil
        }
    }

    static func makePanel() -> NSOpenPanel {
        let openPanel = NSOpenPanel()
        openPanel.message = Text.Preference.OpenPanel.message
        openPanel.prompt = Text.Preference.OpenPanel.prompt
        openPanel.allowsOtherFileTypes = false
        openPanel.canChooseFiles = false
        openPanel.canChooseDirectories = true
        return openPanel
    }

}
