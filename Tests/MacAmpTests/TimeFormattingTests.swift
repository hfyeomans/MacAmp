import Testing
@testable import MacAmp

@Suite("Playlist duration")
struct TimeFormattingTests {
    @Test("Invalid or unknown durations display zero", arguments: [
        -1.0, .nan, .infinity, -.infinity, Double(Int.max), .greatestFiniteMagnitude
    ])
    func invalidDuration(_ seconds: Double) {
        #expect(TimeFormatting.formatDuration(seconds) == "0:00")
    }

    @Test("Truncate partial seconds and preserve total minutes")
    func totalMinutes() {
        #expect(TimeFormatting.formatDuration(59.99) == "0:59")
        #expect(TimeFormatting.formatDuration(60) == "1:00")
        #expect(TimeFormatting.formatDuration(3605.8) == "60:05")
        #expect(TimeFormatting.formatDuration(128_849_018_881) == "2147483648:01")
        #expect(TimeFormatting.formatDuration(Double(Int.max).nextDown) == "153722867280912913:04")
    }
}
