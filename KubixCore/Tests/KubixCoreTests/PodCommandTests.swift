@testable import KubixCore
import Testing

@Suite struct PodCommandTests {
    @Test func everyCommandNamesItsContextNamespaceAndPod() {
        let lines = PodCommand.allCases.map { $0.line(context: "prod", namespace: "team", pod: "web-1") }
        #expect(lines == [
            "kubectl config use-context prod && kubectl config set-context --current --namespace team",
            "kubectl cp --context prod -n team web-1:/app/file.txt ./file.txt",
            "kubectl cp --context prod -n team ./file.txt web-1:/app/file.txt",
            "kubectl exec -it --context prod -n team web-1 -- sh -c 'command -v bash >/dev/null && exec bash || exec sh'",
            "kubectl logs -f --tail=100 --context prod -n team web-1",
        ])
    }

    @Test func contextNamesAreQuotedOnlyWhenTheShellWouldSplitOrExpandThem() {
        #expect(PodCommand.quoted("arn:aws:eks:eu-west-1:123456789012:cluster/prod") == "arn:aws:eks:eu-west-1:123456789012:cluster/prod")
        #expect(PodCommand.quoted("admin@kind-dev") == "admin@kind-dev")
        #expect(PodCommand.quoted("my cluster") == "'my cluster'")
        #expect(PodCommand.quoted("it's $HOME") == "'it'\\''s $HOME'")
        #expect(PodCommand.quoted("~prod") == "'~prod'")
        #expect(PodCommand.quoted("") == "''")
    }
}
