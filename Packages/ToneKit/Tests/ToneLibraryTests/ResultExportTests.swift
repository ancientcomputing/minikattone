import AmpMapper
import Foundation
import Testing
@testable import ToneLibrary

@Test func exportWritesClockPositionsAndEscapes() {
    let suggested = AmpSettings(gain: 5.5, tone: 4.5, reverb: 2, boost: true, mode: .drive)
    let record = ResultRecord(date: Date(timeIntervalSince1970: 0), name: "My tone", songID: 7, title: "Hello, \"World\"",
                              artist: "A", toneTarget: "T", guitar: .humbucker,
                              suggested: suggested, final: suggested.nudged(.dirtier), volume: nil)
    let lines = ResultExport.csv([record]).components(separatedBy: "\r\n")
    #expect(lines[1] == "1970-01-01T00:00:00Z,My tone,7,\"Hello, \"\"World\"\"\",A,T,humbucker,12:30,11:30,9:00,On,drive,1:00,11:30,9:00,On,drive,")
    #expect(lines[0].split(separator: ",").count == ResultExport.header.count)
}
