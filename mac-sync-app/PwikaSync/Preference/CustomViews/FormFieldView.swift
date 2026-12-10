//
//  FormFieldView.swift
//  PwikaSync
//
//  Created by Rajesh Ramachandrakurup on 7/2/21.
//

import Cocoa

class FormFieldView: NSView {

    @IBOutlet weak var urlFieldLabel: NSTextField!
    @IBOutlet weak var connectIdFieldLabel: NSTextField!
    @IBOutlet weak var passwordFieldLabel: NSTextField!

    @IBOutlet weak var urlField: NSTextField!
    @IBOutlet weak var connectIdField: NSTextField!
    @IBOutlet weak var passwordField: NSTextField!
    @IBOutlet weak var addButton: CustomButton!

    var viewModel: PreferenceFormInterface!
    private var connection: SiteConnection?
	
	var folderDidSelected: (() -> Void)?

	override func awakeFromNib() {
		super.awakeFromNib()
		checkFields()
		[urlField, connectIdField, passwordField].forEach { $0?.delegate = self }
		urlField.placeholderString = Text.Preference.TextPlaceholder.url
		connectIdField.placeholderString = Text.Preference.TextPlaceholder.connectId
		
		urlFieldLabel.stringValue = Text.Preference.Label.url
		connectIdFieldLabel.placeholderString = Text.Preference.Label.connectId
		passwordFieldLabel.placeholderString = Text.Preference.Label.password
		addButton.title = Text.Preference.Button.add
		addButton.toolTip = Text.Preference.Tooltip.add
		urlField.toolTip = Text.Preference.Tooltip.url
		connectIdField.toolTip = Text.Preference.Tooltip.connectID
		passwordField.toolTip = Text.Preference.Tooltip.password
	}

    func configure(_ connection: SiteConnection) {
        self.connection = connection
        addButton.title = Text.Preference.Button.update
        addButton.toolTip = Text.Preference.Tooltip.update
        urlField.stringValue = connection.server
        connectIdField.stringValue = connection.username
        passwordField.stringValue = connection.password
        checkFields()
    }

    @IBAction func addButtonAction(_ sender: NSButton) {

        guard let url  = urlField.text,
              url.isValidEntry(.url),
              let connectId = connectIdField.text,
              connectId.isValidEntry(.url),
              let password = passwordField.text,
              password.isValidEntry(.pass) else {
            showAlert(message: Text.Alert.Title.invalidCharacters, info: Text.Alert.Message.invalidCharacters)
            return
        }

        // keeps the folder unless the user asks to change it
        if let connection = connection, let current = FolderAccess.saved(for: connection) {
            showAlert(
                message: Text.Alert.Title.keepFolder,
                info: current.url.path,
                style: .informational,
                okButton: Text.Alert.Button.keepFolder,
                cancelButton: Text.Alert.Button.changeFolder
            ) { [weak self] action in
                // waits for the alert to close before opening the panel
                DispatchQueue.main.async {
                    guard let folder = action == .ok ? current : FolderAccess.choose() else { return }
                    self?.save(url: url, connectId: connectId, password: password, folder: folder)
                }
            }
        } else if let folder = FolderAccess.choose() {
            save(url: url, connectId: connectId, password: password, folder: folder)
        }
    }

    private func save(url: String, connectId: String, password: String, folder: ProjectFolder) {

        guard folder.url.lastPathComponent != "SYNC" else {
            showAlert(message: Text.Alert.Title.selectProjectFolderWithoutSync, info: Text.Alert.Message.selectProjectFolderWithoutSync)
            return
        }

        if connection == nil, viewModel.numberOfConnections >= Constant.maxConnections {
            showAlert(message: Text.Alert.Title.siteLimit, info: Text.Alert.Message.siteLimit)
            return
        }

        let con = SiteConnection(
            uuid: connection?.uuid ?? UUID().uuidString,
            server: url,
            username: connectId,
            password: password,
            localPath: folder.url.path,
            timestamp: .epochNow,
            isDefault: connection?.isDefault ?? false
        )

        let status = connection == nil
            ? viewModel.add(con, bookmark: folder.bookmark)
            : viewModel.modify(con, bookmark: folder.bookmark)
        handle(status: status)
        folderDidSelected?()
    }

    private func handle(status: ConnectionSaveStatus) {
        switch status {
        case .duplicate:
            showAlert(message: Text.Alert.Title.duplicateSite, info: Text.Alert.Message.duplicateSite, callback: {_ in })
        case .unknown:
            showAlert(message: Text.Alert.Title.unknown, info: Text.Alert.Message.unknown, callback: {_ in })
        case .success:
            clear()
            checkFields()
            addButton.title = Text.Preference.Button.add
            addButton.toolTip = Text.Preference.Tooltip.add
        }
    }

    private func clear() {
        [urlField, connectIdField, passwordField].forEach {
            $0?.stringValue = ""
            $0?.isEnabled = false
            $0?.isEnabled = true
        }
        connection = nil
    }

    private func checkFields() {
       let disabled = [urlField, connectIdField, passwordField].contains { ($0?.text?.count ?? 0) == 0 }
        addButton.isEnabled = !disabled
    }
    
}

extension FormFieldView: NSTextFieldDelegate {

    func controlTextDidChange(_ obj: Notification) {
        checkFields()
    }
	
	
	override func keyDown(with event: NSEvent) {
		if window?.firstResponder == addButton {
			if event.keyCode == 36 { // ENTER / RETURN
				addButton.performClick(addButton)
			} else if event.keyCode == 48 { //TAB
				window?.makeFirstResponder(urlField)
			}
		} else {
			super.keyDown(with: event)
		}
	}
	
	func control(_ control: NSControl, textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
		if passwordField == control && commandSelector == #selector(NSResponder.insertTab(_:)) {
			window?.makeFirstResponder(addButton)
			return true
		}
		return false
	}

}
