import Foundation

/// A kubectl command line for one pod, copied for the user to run in their own terminal. Kubix never
/// runs these and does not need kubectl itself.
///
/// Every command but the context switch names its context and namespace explicitly. The switch
/// changes the kubeconfig every terminal shares, so a command that relied on it could land on another
/// cluster after anyone switched again — and two of these copy files into a container.
public enum PodCommand: CaseIterable, Sendable {
    case useContext, copyFromPod, copyToPod, shell, logs

    /// The file paths are placeholders the user edits after pasting, which is quicker than any dialog.
    static let remotePath = "/app/file.txt"
    static let localPath = "./file.txt"

    public var title: String {
        switch self {
        case .useContext: "Switch to This Context and Namespace"
        case .copyFromPod: "Copy File from Pod"
        case .copyToPod: "Copy File to Pod"
        case .shell: "Open Shell"
        case .logs: "Follow Logs"
        }
    }

    public func line(context: String, namespace: String, pod: String) -> String {
        let scope = "--context \(Self.quoted(context)) -n \(Self.quoted(namespace))"
        let pod = Self.quoted(pod)
        return switch self {
        case .useContext:
            "kubectl config use-context \(Self.quoted(context))"
                + " && kubectl config set-context --current --namespace \(Self.quoted(namespace))"
        case .copyFromPod: "kubectl cp \(scope) \(pod):\(Self.remotePath) \(Self.localPath)"
        case .copyToPod: "kubectl cp \(scope) \(Self.localPath) \(pod):\(Self.remotePath)"
        // The same bash-or-sh choice as the in-app shell, so both land in the same shell.
        case .shell: "kubectl exec -it \(scope) \(pod) -- sh -c 'command -v bash >/dev/null && exec bash || exec sh'"
        case .logs: "kubectl logs -f --tail=100 \(scope) \(pod)"
        }
    }

    /// Pod and namespace names are DNS labels and pass through bare, but a context name is whatever the
    /// kubeconfig says — EKS ARNs, spaces, quotes.
    static func quoted(_ word: String) -> String {
        let safe = CharacterSet(charactersIn: "@%+=:,./_-").union(.init(charactersIn: "a"..."z"))
            .union(.init(charactersIn: "A"..."Z")).union(.init(charactersIn: "0"..."9"))
        if !word.isEmpty, word.unicodeScalars.allSatisfy(safe.contains) { return word }
        return "'" + word.replacingOccurrences(of: "'", with: "'\\''") + "'"
    }
}
