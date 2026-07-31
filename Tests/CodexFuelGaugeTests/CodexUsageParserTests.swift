import Foundation
import Testing
@testable import CodexFuelGauge

struct CodexUsageParserTests {
    @Test func parsesWeeklyRemainingPercentage() throws {
        let data = Data(#"""
        [{
          "usage": {
            "secondary": {
              "windowMinutes": 10080,
              "usedPercent": 80,
              "resetsAt": "2026-08-05T04:09:22Z"
            }
          }
        }]
        """#.utf8)

        let snapshot = try CodexUsageParser.parse(data)

        #expect(snapshot.remainingPercent == 20)
        #expect(snapshot.resetsAt != nil)
    }

    @Test func clampsUnexpectedPercentages() throws {
        let data = Data(#"""
        [{"usage":{"secondary":{"windowMinutes":10080,"usedPercent":140}}}]
        """#.utf8)

        #expect(try CodexUsageParser.parse(data).remainingPercent == 0)
    }

    @Test func returnsUnavailableWhenWeeklyWindowIsMissing() throws {
        let data = Data(#"[{"usage":{"primary":null,"secondary":null}}]"#.utf8)

        #expect(try CodexUsageParser.parse(data) == .unavailable)
    }
}
