//
//  RsyncManager.swift
//  PwikaSync
//
//  Created by Rajesh Ramachandrakurup on 30/1/21.
//

import Foundation

public enum OperationType {
    case checkConnection
    case fetchLastOwner
    case download
    case upload
}

public protocol RsyncManagerInterface {
    func execute(_ operation: OperationType, connection: SiteConnection, callback: @escaping BashCallBack)
    func stop(callback: () -> ())
}

public class RsyncManager: RsyncManagerInterface {

    public static let shared = RsyncManager()

    private lazy var bash: BashExecuter = BashExecuter(successCheck: successCheck)

    public func stop(callback: () -> ()) {
        bash.stop(callback: callback)
    }
	
	/// A Helper function to quickly check the version of rsync, This will provide a callback failed , however the console will print the rsync version.
	public func checkVersion(callback: @escaping BashCallBack) {
		execute(Script(file: "version", ext: "sh"), args: [successCheck], dirPath: "/", callback: callback)
	}

    public func execute(_ operation: OperationType, connection: SiteConnection, callback: @escaping BashCallBack) {
		let extraArgs = operation == .fetchLastOwner ? [connection.lastModifiedTextRelativePath] : []
        execute(operation.script, args: extraArgs + connection.basicArgs, dirPath: connection.localPath,
                environment: ["RSYNC_PASSWORD": connection.password], callback: callback)
    }

    private func execute(_ script: Script, args: [String], dirPath: String, environment: [String: String] = [:], callback: @escaping BashCallBack) {
		let finalArgs = [rsyncArg] + args
        bash.execute(script.file, type: script.ext, args: finalArgs, dirPath: dirPath, environment: environment, callback: callback)
    }
	
	// always the app's own rsync: the one in macOS (openrsync since macOS 14)
	// can't talk to an rsync daemon (user@host::module)
	private var rsyncArg: String {
		guard let rsyncPath = Bundle.main.rsyncPath else {
			log.error("❌ RsyncManager \(#line): no rsync binary in the app's Resources")
			return "rsync-missing-from-app"
		}
		return rsyncPath
	}

}

let successCheck = "success"

fileprivate extension SiteConnection {

    // remote connection, success check word: the password goes in the
    // environment instead, so it never shows up in the log or in ps
    var basicArgs: [String] { [remoteSyncAddress, successCheck] }

}

fileprivate extension OperationType {

    var script: Script {
        var file = ""
        switch self {
        case .checkConnection: file = "check-connection"
        case .fetchLastOwner: file = "last-owner"
        case .download: file = "download"
        case .upload: file = "upload"
        }
        return Script(file: file, ext: "sh")
    }

}

fileprivate struct Script {
    let file: String
    let ext: String
}

private extension Bundle {
	
	// debug builds prefer rsync-debug (no sandbox entitlements) when the
	// target bundles it, and otherwise use the regular one
	var rsyncPath: String? {
		#if DEBUG
		if let debugPath = path(forResource: "rsync-debug", ofType: nil) { return debugPath }
		#endif
		return path(forResource: "rsync", ofType: nil)
	}

}
