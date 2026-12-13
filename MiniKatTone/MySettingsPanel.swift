import SwiftData
import SwiftUI
import ToneKit

/// The suggested panel with nudges, plus the player's own saved settings for this sound once there are any.
struct MySettingsPanel: View {
    let vibe: Vibe
    @Query(sort: \UserResult.date, order: .reverse) private var allResults: [UserResult]
    @Environment(\.modelContext) private var context
    @State private var showSuggested = false
    @State private var draft: ResultDraft?

    private var latest: UserResult? {
        allResults.first { $0.vibeID == vibe.id }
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
        TunablePanel(base: vibe.settings) { draft = ResultDraft(new: vibe, settings: $0) }
    }

    private func yourPanel(_ mine: UserResult) -> some View {
        VStack(spacing: 10) {
            AmpPanel(settings: mine.final, volume: mine.volume)
            VStack(spacing: 2) {
                Text(mine.name.isEmpty ? vibe.name : mine.name).font(.headline)
                Text("Saved \(mine.date.formatted(date: .abbreviated, time: .shortened))")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            Button {
                draft = ResultDraft(editing: mine, fallbackName: vibe.name)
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
