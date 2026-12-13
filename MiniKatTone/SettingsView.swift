import AmpMapper
import SwiftData
import SwiftUI
import ToneLibrary
import UniformTypeIdentifiers

struct SettingsView: View {
    let library: SongLibrary
    @Query(sort: \UserResult.date) private var results: [UserResult]
    @AppStorage("guitarType") private var guitar = GuitarType.asSuggested

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Guitar pickups", selection: $guitar) {
                        ForEach(GuitarType.allCases, id: \.self) { Text(name($0)).tag($0) }
                    }
                } footer: {
                    Text("Humbuckers turn Tone up an hour. Single-coils turn it down half an hour.")
                }
                Section {
                    LabeledContent("Saved tones", value: "\(results.count)")
                    ShareLink("Export as CSV", item: ResultsFile(text: csv),
                              preview: SharePreview("MiniKatTone tones"))
                        .disabled(results.isEmpty)
                } header: {
                    Text("My tones")
                } footer: {
                    Text("Your saved tones stay on this device unless you export them.")
                }
                Section {
                    Text("Knob settings for the Boss Katana Mini. All settings are starting points; trust your ears.")
                    Text("Not affiliated with or endorsed by Boss or Roland.")
                    // App Review guideline 5.1.1(i): the privacy policy must be reachable from inside the app.
                    Link("Privacy Policy", destination: URL(string: "https://thisbrain.ai/minikattone/privacy.html")!)
                    Link("Support", destination: URL(string: "https://thisbrain.ai/minikattone/support.html")!)
                } header: {
                    Text("About")
                } footer: {
                    Text("Version \(version)")
                }
            }
            .navigationTitle("Settings")
        }
    }

    /// "1.0 (6)": marketing version and build, for support emails.
    private var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "\(short) (\(build))"
    }

    private var csv: String {
        let songs = Dictionary(uniqueKeysWithValues: library.songs.map { ($0.id, $0) })
        return ResultExport.csv(results.compactMap { $0.record(songs: songs) })
    }

    private func name(_ type: GuitarType) -> String {
        switch type {
        case .asSuggested: "No adjustment"
        case .singleCoil: "Single-coil"
        case .humbucker: "Humbucker"
        case .p90: "P-90"
        }
    }
}

private struct ResultsFile: Transferable {
    let text: String

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .commaSeparatedText) { Data($0.text.utf8) }
            .suggestedFileName("MiniKatTone tones.csv")
    }
}
