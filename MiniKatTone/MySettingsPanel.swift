import AmpMapper
import SwiftData
import SwiftUI
import ToneLibrary

/// What an "I ended up at…" entry is about: a library song or one of the preset sounds.
enum ResultSubject {
    case song(Song)
    case vibe(Vibe)

    /// 0 for sounds; song ids start at 1.
    var songID: Int {
        if case .song(let song) = self { song.id } else { 0 }
    }

    var vibeID: String? {
        if case .vibe(let vibe) = self { vibe.id } else { nil }
    }

    /// The song title or sound name, used as a new tone's default name.
    var title: String {
        switch self {
        case .song(let song): song.title
        case .vibe(let vibe): vibe.name
        }
    }

    var suggested: AmpSettings {
        switch self {
        case .song(let song): song.settings
        case .vibe(let vibe): vibe.settings
        }
    }
}

/// The suggested panel with nudges, plus the player's own saved settings once there are any.
struct MySettingsPanel: View {
    let subject: ResultSubject
    @Query(sort: \UserResult.date, order: .reverse) private var allResults: [UserResult]
    @Environment(\.modelContext) private var context
    @State private var showSuggested = false
    @State private var draft: ResultDraft?

    private var latest: UserResult? {
        allResults.first { $0.songID == subject.songID && $0.vibeID == subject.vibeID }
    }

    var body: some View {
        VStack(spacing: 14) {
            if let latest {
                Picker("Settings shown", selection: $showSuggested) {
                    Text("Yours").tag(false)
                    Text("Suggested").tag(true)
                }
                .pickerStyle(.segmented)
                if showSuggested {
                    suggestedPanel
                } else {
                    yourPanel(latest)
                }
            } else {
                suggestedPanel
            }
        }
        .sheet(item: $draft) { EndedUpView(draft: $0) }
    }

    private var suggestedPanel: some View {
        TunablePanel(base: subject.suggested) { draft = ResultDraft(new: subject, settings: $0) }
    }

    private func yourPanel(_ mine: UserResult) -> some View {
        VStack(spacing: 10) {
            AmpPanel(settings: mine.final, volume: mine.volume)
            VStack(spacing: 2) {
                Text(mine.name.isEmpty ? subject.title : mine.name).font(.headline)
                Text("Saved \(mine.date.formatted(date: .abbreviated, time: .shortened))")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            Button {
                draft = ResultDraft(editing: mine, fallbackName: subject.title)
            } label: { Text("Edit my tone").frame(maxWidth: .infinity) }
                .buttonStyle(.borderedProminent)
            Button("Delete this tone", role: .destructive) {
                context.delete(mine)
                try? context.save()
            }
            .font(.footnote)
        }
    }
}
