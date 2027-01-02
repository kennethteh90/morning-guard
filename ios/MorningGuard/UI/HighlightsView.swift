import SwiftUI
import MorningGuardCore

struct HighlightsView: View {
    @Environment(AppState.self) private var appState
    @State private var search = ""
    @State private var banner: MGBannerPayload?
    @State private var pendingUndoHighlight: BibleHighlight?
    @State private var openReader = false

    private var filtered: [BibleHighlight] {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return appState.bibleHighlightStore.highlights }
        return appState.bibleHighlightStore.highlights.filter {
            $0.label.localizedCaseInsensitiveContains(query)
                || $0.excerpt.localizedCaseInsensitiveContains(query)
                || $0.note.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        List {
            RecoveryPasswordBannerView()
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)

            if filtered.isEmpty {
                Section {
                    VStack(spacing: 16) {
                        ContentUnavailableView(
                            search.isEmpty ? L10n.tr("highlights.empty") : L10n.tr("highlights.no_matches"),
                            systemImage: "bookmark",
                            description: Text(
                                search.isEmpty
                                    ? L10n.tr("highlights.empty.detail")
                                    : L10n.tr("highlights.no_matches.detail")
                            )
                        )
                        if search.isEmpty {
                            Button(L10n.tr("highlights.read_bible")) {
                                openReader = true
                            }
                            .buttonStyle(MGPrimaryButtonStyle())
                            .accessibilityLabel(L10n.tr("a11y.highlights.read_bible"))
                            .accessibilityHint(L10n.tr("a11y.home.read_bible.hint"))
                        }
                    }
                    .padding(.vertical, 12)
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            } else {
                ForEach(filtered) { highlight in
                    HighlightRow(
                        highlight: highlight,
                        note: appState.bibleHighlightStore.displayNote(for: highlight)
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        openPassage(for: highlight)
                    }
                    .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 20))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .accessibilityLabel(highlight.label)
                    .accessibilityHint(L10n.tr("a11y.highlights.row.hint"))
                    .swipeActions(edge: .trailing) {
                        Button(L10n.tr("highlights.delete"), role: .destructive) {
                            deleteWithUndo(highlight)
                        }
                        .accessibilityLabel(L10n.tr("a11y.highlights.delete"))
                        ShareLink(item: BibleVerseCopyFormat.shareText(highlight: highlight)) {
                            Label(L10n.tr("highlights.share"), systemImage: "square.and.arrow.up")
                        }
                        .tint(MGTheme.primaryAction)
                        .accessibilityLabel(L10n.tr("a11y.highlights.share"))
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(MGTheme.background.ignoresSafeArea())
        .navigationTitle(L10n.tr("highlights.title"))
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $search, prompt: L10n.tr("highlights.search_prompt"))
        .accessibilityLabel(L10n.tr("a11y.highlights.title"))
        .accessibilityHint(L10n.tr("a11y.highlights.search.hint"))
        .overlay(alignment: .top) {
            MGBannerOverlay(payload: banner, onUndo: undoDelete)
        }
        .navigationDestination(isPresented: $openReader) {
            BibleReaderView()
        }
        .mgReadableDynamicType()
    }

    private func openPassage(for highlight: BibleHighlight) {
        appState.setBibleTranslation(highlight.translationId)
        appState.setBibleReading(book: highlight.book, chapter: highlight.chapter)
        openReader = true
    }

    private func deleteWithUndo(_ highlight: BibleHighlight) {
        guard let removed = appState.bibleHighlightStore.deleteHighlightReturningRemoved(id: highlight.id) else { return }
        pendingUndoHighlight = removed
        MGBanner.present(.undo(L10n.tr("highlights.removed_undo")), binding: $banner, duration: 5) {
            Task { @MainActor in
                guard pendingUndoHighlight?.id == removed.id else { return }
                pendingUndoHighlight = nil
                await appState.userDataSync.deleteHighlight(removed)
            }
        }
    }

    private func undoDelete() {
        guard let highlight = pendingUndoHighlight else { return }
        appState.bibleHighlightStore.restoreHighlight(highlight)
        pendingUndoHighlight = nil
        banner = nil
        MGHaptics.lightImpact()
    }
}

private struct HighlightRow: View {
    let highlight: BibleHighlight
    let note: String

    var body: some View {
        MGCard(padding: 16) {
            HStack(alignment: .top, spacing: 14) {
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(BibleHighlightColorsUi.color(for: highlight.colorKey))
                    .frame(width: 4)
                    .padding(.vertical, 2)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(highlight.label)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(MGTheme.forestText)
                        Spacer()
                        Text(highlight.translationId.uppercased())
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(MGTheme.inkSecondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(MGTheme.surfaceSubtle, in: Capsule())
                    }

                    Text("“\(BibleVerseCopyFormat.bodyFromHighlight(highlight: highlight))”")
                        .font(.system(.body, design: .serif))
                        .lineSpacing(5)
                        .foregroundStyle(.primary)
                        .lineLimit(5)

                    if !note.isEmpty {
                        Text(note)
                            .font(.subheadline)
                            .foregroundStyle(MGTheme.inkSecondary)
                            .padding(.top, 2)
                            .lineLimit(3)
                    }

                    HStack(spacing: 4) {
                        Text("Tap to read in context")
                            .font(.caption)
                            .foregroundStyle(MGTheme.inkSecondary)
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(MGTheme.inkSecondary)
                    }
                    .padding(.top, 2)
                }
            }
        }
    }
}
