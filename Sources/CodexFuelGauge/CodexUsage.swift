import Foundation

struct CodexUsageSnapshot: Equatable, Sendable {
    let remainingPercent: Double?
    let resetsAt: Date?

    static let unavailable = CodexUsageSnapshot(remainingPercent: nil, resetsAt: nil)
}

enum CodexUsageParser {
    private struct Payload: Decodable {
        let usage: Usage?
    }

    private struct Usage: Decodable {
        let secondary: Window?
    }

    private struct Window: Decodable {
        let windowMinutes: Int?
        let usedPercent: Double
        let resetsAt: Date?
    }

    static func parse(_ data: Data) throws -> CodexUsageSnapshot {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let payloads = try decoder.decode([Payload].self, from: data)
        guard let weekly = payloads
            .compactMap(\.usage?.secondary)
            .first(where: { $0.windowMinutes == nil || $0.windowMinutes == 10_080 })
        else {
            return .unavailable
        }

        let used = min(max(weekly.usedPercent, 0), 100)
        return CodexUsageSnapshot(
            remainingPercent: 100 - used,
            resetsAt: weekly.resetsAt
        )
    }
}

enum CodexBarError: LocalizedError {
    case executableNotFound
    case commandFailed(Int32)

    var errorDescription: String? {
        switch self {
        case .executableNotFound:
            "CodexBar CLI was not found. Install it from CodexBar Settings > Advanced."
        case let .commandFailed(status):
            "CodexBar exited with status \(status). Check CodexBar directly for details."
        }
    }
}

struct CodexBarClient: Sendable {
    private let executableCandidates = [
        "/opt/homebrew/bin/codexbar",
        "/usr/local/bin/codexbar",
        "/Applications/CodexBar.app/Contents/Helpers/CodexBarCLI"
    ]

    func fetchUsage() throws -> CodexUsageSnapshot {
        guard let executable = executableCandidates.first(where: FileManager.default.isExecutableFile) else {
            throw CodexBarError.executableNotFound
        }

        let process = Process()
        let output = Pipe()
        let errors = Pipe()

        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = [
            "usage",
            "--provider", "codex",
            "--source", "auto",
            "--format", "json"
        ]
        process.standardOutput = output
        process.standardError = errors

        try process.run()
        process.waitUntilExit()

        let outputData = output.fileHandleForReading.readDataToEndOfFile()
        _ = errors.fileHandleForReading.readDataToEndOfFile()

        guard process.terminationStatus == 0 else {
            throw CodexBarError.commandFailed(process.terminationStatus)
        }

        return try CodexUsageParser.parse(outputData)
    }
}
