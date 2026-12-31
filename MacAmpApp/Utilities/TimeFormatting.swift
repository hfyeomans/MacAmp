import Foundation

/// Shared time formatting for duration displays across playlist and track info views.
enum TimeFormatting {
    /// Format a duration in seconds as "M:SS" (e.g., 125.0 -> "2:05").
    static func formatDuration(_ seconds: Double) -> String {
        guard seconds >= 0, let totalSeconds = Int(exactly: seconds.rounded(.towardZero)) else {
            return "0:00"
        }
        let minutes = totalSeconds / 60
        let secs = totalSeconds % 60
        return "\(minutes):" + String(format: "%02d", secs)
    }
}
