import AppKit
import KubixCore
import SwiftUI

enum PodCommandClipboard {
    @MainActor static func copy(_ line: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(line, forType: .string)
    }
}

/// kubectl commands for the selected pod, copied for the user's own terminal. A menu rather than
/// one button per command because none of them changes anything in Kubix: they are a clipboard
/// shortcut, and five more round buttons would outweigh the actions that are the app's own.
struct PodCommandMenu: View {
    let store: AppStore
    let actions: AppActions

    var body: some View {
        let uid = store.listTable.selectedUID
        Menu {
            ForEach(PodCommand.allCases, id: \.self) { command in
                Button(command.title) {
                    if let uid, let line = actions.podCommand(command, uid: uid) { PodCommandClipboard.copy(line) }
                }
            }
        } label: {
            Image(systemName: "doc.on.clipboard").frame(width: 16, height: 16)
        }
        .menuStyle(.button)
        .menuIndicator(.hidden)
        .buttonStyle(.bordered)
        .buttonBorderShape(.circle)
        .controlSize(.extraLarge)
        .fixedSize()
        .disabled(uid == nil)
        .help("Copy a kubectl command for the selected pod")
        .accessibilityIdentifier("pod-command-menu")
    }
}
