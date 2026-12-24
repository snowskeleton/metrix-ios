import Foundation
import Observation

/// Runs one change on the server at a time and holds on to what went wrong.
@Observable @MainActor
final class Edit {
    private(set) var isRunning = false
    var errorMessage: String?

    /// Returns whether the change was made. It runs to the end even if the screen goes away.
    @discardableResult
    func run(_ change: @escaping @MainActor () async throws -> Void) async -> Bool {
        guard !isRunning else { return false }
        isRunning = true
        errorMessage = nil
        defer { isRunning = false }
        do {
            try await Task { try await change() }.value
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
