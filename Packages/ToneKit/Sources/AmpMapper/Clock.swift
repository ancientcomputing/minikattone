import Foundation

/// Knob values are 0...10: 0 = 7:00, 5 = 12:00, 10 = 5:00 (one unit per clock hour).
public enum Clock {
    public static let range: ClosedRange<Double> = 0...10

    /// Clamps to the knob's travel and rounds to a half-hour step.
    public static func snap(_ value: Double) -> Double {
        (min(max(value, range.lowerBound), range.upperBound) * 2).rounded() / 2
    }

    public static func label(_ value: Double) -> String {
        let minutes = 7 * 60 + Int(snap(value) * 60)
        let hour = (minutes / 60) % 12
        return String(format: "%d:%02d", hour == 0 ? 12 : hour, minutes % 60)
    }

    /// Parses "9:30". Returns nil for positions outside the knob's travel.
    public static func value(_ text: String) -> Double? {
        let parts = text.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2, (1...12).contains(parts[0]), (0..<60).contains(parts[1]) else { return nil }
        let value = Double((parts[0] - 7 + 12) % 12) + Double(parts[1]) / 60
        return range.contains(value) ? value : nil
    }
}
