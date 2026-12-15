import AppKit
import KubixCore

/// Return dispatches only with the table focused. Menus bind to the right-clicked row.
///
/// Every action is optional and offered independently: a deployment row has logs but nothing to
/// exec into, and a menu that appeared only when a shell was available would have taken Logs with it.
final class ResourceNSTableView: NSTableView {
    var openShell: ((Int, Bool) -> (@MainActor () -> Void)?)?
    var openLogs: ((Int) -> (@MainActor () -> Void)?)?
    var deletePod: ((Int) -> AppActions.PodDeleteMenuAction?)?
    var podCommand: ((Int, PodCommand) -> String?)?
    private var menuShell: (@MainActor () -> Void)?
    private var menuLogs: (@MainActor () -> Void)?
    private var menuDelete: AppActions.PodDeleteMenuAction?

    override func keyDown(with event: NSEvent) {
        if [36, 76].contains(event.keyCode), event.modifierFlags.isDisjoint(with: [.command, .control, .option, .shift]) {
            // A shell opens in one pod; with several selected there is no telling which was meant.
            if numberOfSelectedRows == 1 { openShell?(selectedRow, false)?() }
        } else { super.keyDown(with: event) }
    }

    override func menu(for event: NSEvent) -> NSMenu? {
        let clicked = row(at: convert(event.locationInWindow, from: nil))
        menuShell = openShell?(clicked, true)
        menuLogs = openLogs?(clicked)
        menuDelete = deletePod?(clicked)
        let commands = PodCommand.allCases.compactMap { command in
            podCommand?(clicked, command).map { (command.title, $0) }
        }
        let items = [
            menuShell.map { _ in ("Shell", #selector(shellFromMenu)) },
            menuLogs.map { _ in ("Logs", #selector(logsFromMenu)) },
        ].compactMap { $0 }
        guard !items.isEmpty || !commands.isEmpty || menuDelete != nil else { return nil }
        let menu = NSMenu()
        for (title, selector) in items {
            let item = NSMenuItem(title: title, action: selector, keyEquivalent: "")
            item.target = self
            menu.addItem(item)
        }
        if !commands.isEmpty {
            menu.addItem(.separator())
            let submenu = NSMenu()
            for (title, line) in commands {
                let item = NSMenuItem(title: title, action: #selector(copyCommandFromMenu(_:)), keyEquivalent: "")
                item.target = self
                item.representedObject = line
                item.toolTip = line
                submenu.addItem(item)
            }
            let parent = NSMenuItem(title: "Copy kubectl Command", action: nil, keyEquivalent: "")
            parent.submenu = submenu
            menu.addItem(parent)
        }
        if let menuDelete {
            if menu.numberOfItems > 0 { menu.addItem(.separator()) }
            let title = menuDelete.pods > 1 ? "Delete \(menuDelete.pods) Pods…" : "Delete Pod…"
            let item = NSMenuItem(title: title, action: #selector(deleteFromMenu), keyEquivalent: "")
            item.target = self
            menu.addItem(item)
        }
        return menu
    }

    @objc private func copyCommandFromMenu(_ sender: NSMenuItem) {
        if let line = sender.representedObject as? String { PodCommandClipboard.copy(line) }
    }

    @objc private func deleteFromMenu() {
        let action = menuDelete
        menuDelete = nil
        action?.perform()
    }

    @objc private func shellFromMenu() {
        let action = menuShell
        menuShell = nil
        action?()
    }

    @objc private func logsFromMenu() {
        let action = menuLogs
        menuLogs = nil
        action?()
    }
}
