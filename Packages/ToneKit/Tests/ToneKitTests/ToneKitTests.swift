import Foundation
import Testing
@testable import ToneKit

@Test func clockRoundTrips() {
    #expect(Clock.value("7:00") == 0)
    #expect(Clock.value("12:00") == 5)
    #expect(Clock.value("5:00") == 10)
    #expect(Clock.value("6:00") == nil)
    for step in 0...20 { #expect(Clock.value(Clock.label(Double(step) / 2)) == Double(step) / 2) }
}

/// Type, Gain, Bass, Middle and Treble for every preset, as on the Katana Mini cheat sheet.
@Test func presetsMatchCheatSheet() {
    let sheet: [(String, AmpMode, String, String, String, String)] = [
        ("Pure clean", .clean, "9:00", "12:00", "10:00", "2:00"),
        ("Surf", .clean, "9:00", "1:00", "10:00", "2:00"),
        ("Jazz clean", .clean, "10:00", "1:00", "1:00", "10:00"),
        ("Edge of breakup", .crunch, "8:00", "12:00", "12:00", "1:00"),
        ("SRV blues", .crunch, "11:00", "11:00", "2:00", "1:00"),
        ("British crunch", .crunch, "12:00", "12:00", "12:00", "2:00"),
        ("Classic rock scoop", .crunch, "2:00", "1:00", "10:00", "2:00"),
        ("Santana lead", .brown, "11:00", "12:00", "3:00", "10:00"),
        ("Heavy rock scoop", .brown, "1:00", "1:00", "9:00", "1:00"),
        ("Melodic rock solo", .brown, "12:00", "12:00", "2:00", "12:00"),
        ("Classic metal", .brown, "2:00", "1:00", "12:00", "2:00"),
        ("Thrash metal", .brown, "3:00", "2:00", "8:00", "2:00"),
        ("Modern metal", .brown, "3:00", "2:00", "10:00", "1:00"),
    ]
    #expect(Vibe.all.map(\.name) == sheet.map(\.0))
    for (vibe, row) in zip(Vibe.all, sheet) {
        let s = vibe.settings
        #expect(s.mode == row.1, "\(vibe.name) type")
        #expect([s.gain, s.bass, s.middle, s.treble].map(Clock.label) == [row.2, row.3, row.4, row.5], "\(vibe.name)")
    }
    #expect(Set(Vibe.all.map(\.id)).count == Vibe.all.count)
}

/// The delay table says metal rhythm is played dry.
@Test func metalPresetsHaveDelayOff() {
    for id in ["heavyscoop", "classicmetal", "thrash", "modern"] {
        #expect(Vibe.all.first { $0.id == id }!.settings.delayIsOff, "\(id)")
    }
    #expect(!Vibe.all.first { $0.id == "santana" }!.settings.delayIsOff)
}

@Test func nudgesStayOnTheKnob() {
    for vibe in Vibe.all {
        for nudge in Nudge.allCases {
            var s = vibe.settings
            for _ in 0..<40 {
                s = s.nudged(nudge)
                #expect([s.gain, s.bass, s.middle, s.treble, s.delayTime, s.delayLevel].allSatisfy(Clock.range.contains))
                #expect(s.mode == vibe.settings.mode)
            }
        }
    }
}

@Test func nudgesMoveTheRightKnob() {
    let s = Vibe.all.first { $0.id == "british" }!.settings
    #expect(s.nudged(.dirtier).gain == s.gain + 0.5)
    #expect(s.nudged(.darker).treble == s.treble - 0.5)
    #expect(s.nudged(.moreMids).middle == s.middle + 0.5)
    #expect(s.nudged(.lessMids).middle == s.middle - 0.5)
    #expect(s.nudged(.wetter).delayLevel == s.delayLevel + 0.5)
    #expect(s.nudged(.moreMids).bass == s.bass)
}

@Test func guitarAdjustments() {
    let s = Vibe.all.first { $0.id == "british" }!.settings
    #expect(s.adjusted(for: .asSuggested) == s)
    #expect(s.adjusted(for: .humbucker) == s)
    #expect(s.adjusted(for: .p90) == s)
    let single = s.adjusted(for: .singleCoil)
    #expect(single.gain == s.gain + 0.5 && single.treble == s.treble - 0.5)
    #expect(single.bass == s.bass && single.middle == s.middle)
    let hot = s.adjusted(for: .highOutput)
    #expect(hot.gain == s.gain - 1 && hot.bass == s.bass - 0.5 && hot.middle == s.middle - 0.5)
    #expect(hot.treble == s.treble)
}

@Test func exportWritesClockPositionsAndEscapes() {
    let suggested = Vibe.all.first { $0.id == "santana" }!.settings
    let record = ResultRecord(date: Date(timeIntervalSince1970: 0), name: "Hello, \"World\"", sound: "Santana lead",
                              guitar: .highOutput, suggested: suggested, final: suggested.nudged(.dirtier), volume: nil)
    let lines = ResultExport.csv([record]).components(separatedBy: "\r\n")
    #expect(lines[1] == "1970-01-01T00:00:00Z,\"Hello, \"\"World\"\"\",Santana lead,highOutput,"
        + "Brown,11:00,12:00,3:00,10:00,12:00,10:00,Brown,11:30,12:00,3:00,10:00,12:00,10:00,")
    #expect(lines[0].split(separator: ",").count == ResultExport.header.count)
}

@Test func exportShowsDelayOff() {
    let s = Vibe.all.first { $0.id == "thrash" }!.settings
    let line = ResultExport.csv([ResultRecord(date: .now, name: "T", sound: "Thrash metal", guitar: .asSuggested,
                                              suggested: s, final: s, volume: 5)]).components(separatedBy: "\r\n")[1]
    #expect(line.hasSuffix(",Off,12:00"))
}
