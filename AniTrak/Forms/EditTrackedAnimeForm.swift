//
//  EditTrackedAnimeForm.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/4/26.
//

import SwiftUI
import SwiftData
import Toasts

struct EditTrackedAnimeForm: View {

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.presentToast) var presentToast

    @Bindable var currentTrackedAnime: TrackedAnime

    @State private var showDeleteConfirmation = false
    @State private var showEpisodeCountAlert = false
    @State private var episodeCountInput = 0

    private var statusName: String { currentTrackedAnime.statusName }

    var body: some View {
        Form {
            if let anime = currentTrackedAnime.anime {
                headerSection(anime)
                trackingSection
                displayTitleSection(anime)
                yourScoreSection
                detailsSection(anime)

                if !anime.createdLocally {
                    malSection(anime)
                }

                if let synopsis = anime.synopsis, !synopsis.isEmpty {
                    Section("Synopsis") {
                        Text(synopsis)
                            .font(.callout)
                    }
                }
            } else {
                Section {
                    Text("This tracking record isn't linked to an anime.")
                        .foregroundStyle(.secondary)
                }
                trackingSection
            }

            actionsSection
        }
        .navigationTitle(currentTrackedAnime.displayTitle)
        .navigationBarTitleDisplayMode(.inline)
        .contentMargins(.top, 8, for: .scrollContent)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    save { currentTrackedAnime.incrementEpisode() }
                } label: {
                    Label("Increment Episode", systemImage: "plus.circle.fill")
                }
                .disabled(!currentTrackedAnime.canIncrementEpisode)

                Button {
                    save { currentTrackedAnime.markOnHold() }
                } label: {
                    Label("Put On Hold", systemImage: "pause.circle")
                }
                .disabled(statusName == "on_hold")

                Button {
                    save { currentTrackedAnime.markDropped() }
                } label: {
                    Label("Drop", systemImage: "xmark.circle")
                }
                .disabled(statusName == "dropped")
            }
        }
        .confirmationDialog(
            "Delete this tracking record?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                deleteTracking()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("\(currentTrackedAnime.displayTitle) Tracked record removed.")
        }
        .alert("Set Episode Count", isPresented: $showEpisodeCountAlert) {
            TextField("Episodes", value: $episodeCountInput, format: .number)
                #if os(iOS)
                .keyboardType(.numberPad)
                #endif

            Button("Save") {
                applyEpisodeCount()
            }

            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Enter the total number of episodes for this anime.")
        }
    }

    private func applyEpisodeCount() {
        guard let anime = currentTrackedAnime.anime else { return }
        save { anime.updateEpisodeTotal(episodeCountInput) }
        presentToast(ToastValue(
            icon: Image(systemName: "checkmark.circle.fill"),
            message: "Episode count set to \(anime.episodes)"
        ))
    }


    private func headerSection(_ anime: Anime) -> some View {
        Section {
            HStack(alignment: .top, spacing: 16) {
                posterView(anime)

                VStack(alignment: .leading, spacing: 6) {
                    Text(anime.shownTitle)
                        .font(.title3.bold())
                        .lineLimit(3)

                    Text("\(prettify(anime.seasonName)) \(anime.year.formatted(.number.grouping(.never)))")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)

                    Text(prettify(anime.mediaTypeName))
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.accentColor.opacity(0.15))
                        .foregroundStyle(.tint)
                        .clipShape(Capsule())

                    if anime.createdLocally {
                        Label("Created Locally", systemImage: "internaldrive")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func posterView(_ anime: Anime) -> some View {
        if let posterString = anime.poster, let url = URL(string: posterString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                case .failure:
                    posterPlaceholder
                case .empty:
                    ProgressView()
                @unknown default:
                    posterPlaceholder
                }
            }
            .frame(width: 100, height: 150)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        } else {
            posterPlaceholder
                .frame(width: 100, height: 150)
        }
    }

    private var posterPlaceholder: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(.quaternary)
            .overlay {
                Image("AniTrakGenericTem")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .foregroundStyle(.secondary)
            }
    }


    private var trackingSection: some View {
        Section("Tracking") {
            HStack {
                Text(prettify(statusName))
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(ResolveStatusColor(status: statusName).opacity(0.15))
                    .foregroundStyle(ResolveStatusColor(status: statusName))
                    .clipShape(Capsule())

                Spacer()

                Text("EP \(currentTrackedAnime.episodesWatched)/\(currentTrackedAnime.episodesTotal > 0 ? "\(currentTrackedAnime.episodesTotal)" : "?")")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            if let progress = currentTrackedAnime.progress {
                ProgressView(value: progress)
                    .tint(.accentColor)
            }
        }
    }

    private var actionsSection: some View {
        Section {
            Button {
                save { currentTrackedAnime.instaComplete() }
            } label: {
                Label("Insta Complete", systemImage: "checkmark.seal.fill")
            }
            .disabled(statusName == "completed")

            Button {
                addEpisode()
            } label: {
                Label("Add Episode", systemImage: "plus.rectangle.on.rectangle")
            }
            .disabled(currentTrackedAnime.anime == nil)

            Button {
                save { currentTrackedAnime.rewatch() }
            } label: {
                Label("Rewatch", systemImage: "arrow.counterclockwise")
            }

            Button(role: .destructive) {
                showDeleteConfirmation = true
            } label: {
                Label("Delete Tracking", systemImage: "trash")
            }
        }
    }

    private func addEpisode() {
        guard let anime = currentTrackedAnime.anime else { return }
        save { anime.updateEpisodeTotal(max(anime.episodes, currentTrackedAnime.episodesWatched) + 1) }
        presentToast(ToastValue(
            icon: Image(systemName: "plus.circle.fill"),
            message: "Episode count set to \(anime.episodes)"
        ))
    }

    private func save(_ action: () -> Void) {
        action()
        try? context.save()
        Haptics.success()
    }

    private func deleteTracking() {
        currentTrackedAnime.isDeleted = true
        currentTrackedAnime.lastModified = Date()
        try? context.save()
        Haptics.success()
        presentToast(ToastValue(
            icon: Image(systemName: "trash.fill"),
            message: "Stopped tracking \(currentTrackedAnime.displayTitle)"
        ))
        dismiss()
    }



    private func titleOptions(_ anime: Anime) -> [String] {
        var options: [String] = []
        let candidates = [anime.title, anime.titleShort, anime.titleRomanized, anime.titleKana]
        for candidate in candidates {
            if let candidate, !candidate.isEmpty, !options.contains(candidate) {
                options.append(candidate)
            }
        }
        if !options.contains(anime.shownTitle) {
            options.insert(anime.shownTitle, at: 0)
        }
        return options
    }

    private var shownTitleBinding: Binding<String> {
        Binding(
            get: { currentTrackedAnime.anime?.shownTitle ?? "" },
            set: { newValue in
                currentTrackedAnime.anime?.shownTitle = newValue
                try? context.save()
            }
        )
    }

    private func displayTitleSection(_ anime: Anime) -> some View {
        Section("Display Title") {
            Picker("Shown Title", selection: shownTitleBinding) {
                ForEach(titleOptions(anime), id: \.self) { option in
                    Text(option).tag(option)
                }
            }
            .pickerStyle(.menu)
        }
    }


    private var scoreBinding: Binding<Double> {
        Binding(
            get: { Double(currentTrackedAnime.yourScore ?? 0) },
            set: { newValue in
                currentTrackedAnime.yourScore = newValue == 0 ? nil : Float(newValue)
            }
        )
    }

    private var yourScoreSection: some View {
        Section("Your Score") {
            HStack(spacing: 12) {
                Slider(value: scoreBinding, in: 0...10, step: 0.5) { editing in
                    if !editing {
                        try? context.save()
                    }
                }

                Text(currentTrackedAnime.yourScore.map { String(format: "%.1f", $0) } ?? "—")
                    .font(.headline.monospacedDigit())
                    .frame(width: 44, alignment: .trailing)
            }

            if currentTrackedAnime.yourScore == nil {
                Text("Slide to rate (0 = not rated)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }


    private func detailsSection(_ anime: Anime) -> some View {
        Section("Details") {
            
            
            if let startedWatching = currentTrackedAnime.startedWatching {
                LabeledContent("Started Watching", value: startedWatching.formatted(date: .abbreviated, time: .omitted))
            }

            if let lastWatched = currentTrackedAnime.lastWatched {
                LabeledContent("Last Watched", value: lastWatched.formatted(date: .abbreviated, time: .omitted))
            }
            
            LabeledContent("Year", value: anime.year.formatted(.number.grouping(.never)))

            Button {
                episodeCountInput = anime.episodes
                showEpisodeCountAlert = true
            } label: {
                HStack {
                    Text("Episodes")
                        .foregroundStyle(.primary)
                    Spacer()
                    Text(anime.episodes > 0 ? "\(anime.episodes)" : "?")
                        .foregroundStyle(.secondary)
                    Image(systemName: "pencil")
                        .font(.caption)
                        .foregroundStyle(.tint)
                }
            }
            .buttonStyle(.plain)

            LabeledContent("Season", value: prettify(anime.seasonName))
            LabeledContent("Media Type", value: prettify(anime.mediaTypeName))
            LabeledContent("Original Source", value: prettify(anime.originalSourceName))
            LabeledContent("Air Day", value: prettify(anime.airDayName))

            if let episodeTime = anime.episodeTime {
                LabeledContent("Episode Length", value: "\(episodeTime / 60) min")
            }

            if let onAir = anime.onAir {
                LabeledContent("Aired From", value: onAir.formatted(date: .abbreviated, time: .omitted))
            }

            if let offAir = anime.offAir {
                LabeledContent("Aired To", value: offAir.formatted(date: .abbreviated, time: .omitted))
            }

            if !anime.studios.isEmpty {
                LabeledContent("Studios", value: anime.studios.joined(separator: ", "))
            }

            if !anime.tags.isEmpty {
                LabeledContent("Tags", value: anime.tags.joined(separator: ", "))
            }

            LabeledContent("Added", value: anime.added.formatted(date: .abbreviated, time: .omitted))
        }
    }

    // MARK: - MyAnimeList

    private func malSection(_ anime: Anime) -> some View {
        Section("MyAnimeList") {
            if let malScore = anime.malScore {
                LabeledContent("Score", value: String(format: "%.2f", malScore))
            }

            if let malRank = anime.malRank {
                LabeledContent("Rank", value: "#\(malRank)")
            }

            if let watching = anime.malWatching {
                LabeledContent("Watching", value: watching.formatted())
            }

            if let completed = anime.malCompleted {
                LabeledContent("Completed", value: completed.formatted())
            }

            if let onHold = anime.malOnHold {
                LabeledContent("On Hold", value: onHold.formatted())
            }

            if let dropped = anime.malDropped {
                LabeledContent("Dropped", value: dropped.formatted())
            }

            if let planToWatch = anime.malPlanToWatch {
                LabeledContent("Plan to Watch", value: planToWatch.formatted())
            }

            if let lastSynced = anime.lastSynced {
                LabeledContent("Last Synced", value: lastSynced.formatted(date: .abbreviated, time: .shortened))
            }
        }
    }


    private func prettify(_ name: String) -> String {
        name.replacingOccurrences(of: "_", with: " ").capitalized
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Anime.self, TrackedAnime.self,
        configurations: config
    )
    let context = container.mainContext

    let anime = Anime(
        dbAnimeId: 1,
        malAnimeId: 9756,
        title: "Mahou Shoujo Madoka★Magica",
        shownTitle: "Mahou Shoujo Madoka★Magica",
        year: 2011,
        episodes: 12,
        createdLocally: false,
        season: "winter",
        mediaType: "tv",
        originalSource: "original",
        airDay: "friday",
        tags: ["Drama", "Mahou Shoujo", "Psychological"],
        studios: ["Shaft"],
        titleShort: "Madoka Magica",
        titleRomanized: "Puella Magi Madoka Magica",
        titleKana: "魔法少女まどか☆マギカ",
        synopsis: "Madoka Kaname and Sayaka Miki are regular middle school girls with regular lives, but everything changes when they encounter Kyuubey, a cat-like magical familiar.",
        malScore: 8.35,
        malRank: 245,
        poster: "https://cdn.myanimelist.net/images/anime/11/55225l.jpg",
        episodeTime: 1440
    )
    context.insert(anime)

    let trackedAnime = TrackedAnime(
        anime: anime,
        statusName: "watching",
        episodesWatched: 8,
        startedWatching: Date(yyyyMMdd: "2026-06-16"),
        lastWatched: Date(yyyyMMdd: "2026-06-25"),
        progress: 8.0 / 12.0,
        timeWatched: 192
    )
    context.insert(trackedAnime)

    return NavigationStack {
        EditTrackedAnimeForm(currentTrackedAnime: trackedAnime)
            .modelContainer(container)
    }
}
