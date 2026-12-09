import Foundation

extension Task where Failure == Error {
    static func synchronous(priority: TaskPriority? = nil, operation: @escaping @Sendable () async throws -> Success) throws -> Success {
        let semaphore = DispatchSemaphore(value: 0)
        var result: Result<Success, Error>!

        _ = Task<Void, Never>(priority: priority) {
            do {
                let value = try await operation()
                result = .success(value)
            } catch {
                result = .failure(error)
            }
            semaphore.signal()
        }
        semaphore.wait()
        return try result.get()
    }
}
