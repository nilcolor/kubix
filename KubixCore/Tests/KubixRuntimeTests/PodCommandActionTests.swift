@testable import KubixCore
import KubixRuntime
import Testing

@Suite @MainActor struct PodCommandActionTests {
    @Test func aCommandNamesTheClickedRowInTheSelectedContext() async throws {
        let owner = try PodShellTestOwner(transport: WatchTestTransport())
        owner.actions.selectRow(uid: "uid-0")
        #expect(owner.actions.podCommand(.logs, uid: "uid-1") == "kubectl logs -f --tail=100 --context first -n team pod-1")
        #expect(owner.actions.podCommand(.useContext, uid: "uid-1")?.hasPrefix("kubectl config use-context first ") == true)
        await owner.actions.shutdownAndWait()
    }

    @Test func nothingIsOfferedForAnUnknownRowOrADeployment() async throws {
        let owner = try PodShellTestOwner(transport: WatchTestTransport())
        #expect(owner.actions.podCommand(.shell, uid: "uid-missing") == nil)
        owner.actions.clearList(.deployments)
        #expect(owner.actions.podCommand(.shell, uid: "uid-0") == nil)
        await owner.actions.shutdownAndWait()
    }
}
