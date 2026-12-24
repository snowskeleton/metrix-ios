import Foundation
import Observation

/// Holds one screen's data. Old data stays visible while new data loads.
@Observable @MainActor
final class Loader<Value: Sendable> {
    private(set) var value: Value?
    private(set) var errorMessage: String?
    private(set) var isLoading = false
    @ObservationIgnored private var latest = 0

    func load(_ operation: () async throws -> Value) async {
        latest += 1
        let request = latest
        isLoading = true
        do {
            let loaded = try await operation()
            guard request == latest, !Task.isCancelled else { return finish(request) }
            value = loaded
            errorMessage = nil
        } catch {
            // Leaving a screen or changing a filter cancels its request; that's no failure.
            if request == latest, !Task.isCancelled, (error as? URLError)?.code != .cancelled, !(error is CancellationError) {
                errorMessage = error.localizedDescription
            }
        }
        finish(request)
    }

    private func finish(_ request: Int) {
        if request == latest { isLoading = false }
    }
}
