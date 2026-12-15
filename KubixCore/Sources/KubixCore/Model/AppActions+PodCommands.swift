import Foundation

public extension AppActions {
    /// nil when there is nothing to offer, so the menu leaves the commands out rather than disabling
    /// them. Resolved at the moment of the click from the row and the selected context, so a command
    /// never names a pod from a namespace the list has since left.
    func podCommand(_ command: PodCommand, uid: String) -> String? {
        guard store.listKind.supportsCommands, !store.isLoadingConfiguration,
              let context = store.selectedContext,
              let row = store.rows.first(where: { $0.id == uid }), let name = row.metadata.name,
              row.metadata.namespace == store.selectedNamespace else { return nil }
        return command.line(context: context.name, namespace: store.selectedNamespace, pod: name)
    }
}
