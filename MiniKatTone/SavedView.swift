import AmpMapper
import SwiftData
import SwiftUI
import ToneLibrary

/// The Saved screen: the player's own tones and their favorite songs, switched from a bottom bar.
struct SavedView: View {
    enum Section: String {
        case tones, favorites
    }

    let library: SongLibrary
    @AppStorage("savedSection") private var section = Section.tones
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                switch section {
                case .tones: MyTonesList(library: library)
                case .favorites: FavoritesList(library: library)
                }
            }
            .navigationTitle(section == .tones ? "My tones" : "Favorites")
            .navigationDestination(for: Song.self) { SongDetailView(song: $0) }
            .navigationDestination(for: UserResult.self) { ToneDetailView(tone: $0, library: library) }
            .toolbar {
                ToolbarItem(placement: .bottomBar) {
                    Button("Back", systemImage: "arrow.left") { dismiss() }
                }
                ToolbarSpacer(.flexible, placement: .bottomBar)
                ToolbarItemGroup(placement: .bottomBar) {
                    sectionButton(.tones, "My tones", "bookmark")
                    sectionButton(.favorites, "Favorites", "star")
                }
            }
        }
    }

    private func sectionButton(_ value: Section, _ title: String, _ icon: String) -> some View {
        let isSelected = section == value
        // Icon over caption, like a tab bar item: a plain Label shows only its icon in a bottom bar.
        return Button { section = value } label: {
            VStack(spacing: 2) {
                Image(systemName: isSelected ? icon + ".fill" : icon).font(.body)
                Text(title).font(.caption2)
            }
            .frame(minWidth: 72)
        }
        .tint(isSelected ? .accentColor : .secondary)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// What a saved tone is for, for display.
struct ToneSubject {
    let title: String
    let detail: String
    let song: Song?

    init(_ tone: UserResult, library: SongLibrary) {
        if let vibeID = tone.vibeID {
            let vibe = Vibe.all.first { $0.id == vibeID }
            title = vibe?.name ?? "Removed sound"
            detail = "Preset sound"
            song = nil
        } else {
            song = library.songs.first { $0.id == tone.songID }
            title = song?.title ?? "Removed song"
            detail = song?.artist ?? ""
        }
    }

    func name(of tone: UserResult) -> String { tone.name.isEmpty ? title : tone.name }
}

struct MyTonesList: View {
    let library: SongLibrary
    @Query(sort: \UserResult.date, order: .reverse) private var tones: [UserResult]
    @Environment(\.modelContext) private var context

    var body: some View {
        List {
            ForEach(tones) { tone in
                let subject = ToneSubject(tone, library: library)
                NavigationLink(value: tone) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(subject.name(of: tone))
                        Text([subject.title, subject.detail].filter { !$0.isEmpty }.joined(separator: " · "))
                            .font(.footnote).foregroundStyle(.secondary)
                        Text(summary(tone.final))
                            .font(.caption).monospacedDigit().foregroundStyle(.secondary)
                    }
                }
            }
            .onDelete { offsets in
                offsets.map { tones[$0] }.forEach(context.delete)
                try? context.save()
            }
        }
        .overlay {
            if tones.isEmpty {
                ContentUnavailableView("No saved tones yet", systemImage: "bookmark",
                                       description: Text("Tap \"I ended up at…\" under a sound or song to save your settings."))
            }
        }
    }

    private func summary(_ s: AmpSettings) -> String {
        "\(s.mode == .clean ? "Clean" : "Drive")\(s.boost ? " + Boost" : "") · Gain \(Clock.label(s.gain)) · "
            + "Tone \(Clock.label(s.tone)) · Reverb \(Clock.label(s.reverb))"
    }
}

struct ToneDetailView: View {
    let tone: UserResult
    let library: SongLibrary
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var draft: ResultDraft?
    @State private var confirmDelete = false

    var body: some View {
        let subject = ToneSubject(tone, library: library)
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(subject.name(of: tone)).font(.title2.bold())
                    Text("Saved \(tone.date.formatted(date: .abbreviated, time: .shortened))")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                AmpPanel(settings: tone.final, volume: tone.volume)
                if let song = subject.song {
                    NavigationLink(value: song) {
                        LabeledContent("For", value: "\(song.title) · \(song.artist)")
                    }
                } else {
                    LabeledContent("For", value: "\(subject.title) (\(subject.detail.lowercased()))")
                }
                Button {
                    draft = ResultDraft(editing: tone, fallbackName: subject.title)
                } label: { Text("Edit").frame(maxWidth: .infinity) }
                    .buttonStyle(.borderedProminent)
                Button("Delete this tone", role: .destructive) { confirmDelete = true }
                    .font(.footnote)
                    .frame(maxWidth: .infinity)
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $draft) { EndedUpView(draft: $0) }
        .confirmationDialog("Delete this tone?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                context.delete(tone)
                try? context.save()
                dismiss()
            }
        }
    }
}
