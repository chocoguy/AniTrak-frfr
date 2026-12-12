//
//  SeasonalForm.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/4/26.
//

import SwiftUI
import SwiftData
import Toasts

struct SeasonalForm: View {

    @Environment(\.modelContext) private var context
    @Environment(\.presentToast) var presentToast

    @Query private var allTracked: [TrackedAnime]

    @State private var results: [AnimeSearchResult] = []
    @State private var isLoading = false
    @State private var loadFailed = false
    @State private var importingIds: Set<Int> = []

    @State private var showNoEpisodesAlert = false
    @State private var userEpisodesCount: Int = 12
    @State private var pendingAnime: Anime?

    private var trackedMalIds: Set<Int> {
        Set(allTracked.compactMap { $0.anime?.malAnimeId })
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading && results.isEmpty {
                    ProgressView("Loading season...")
                } else if loadFailed && results.isEmpty {
                    ContentUnavailableView {
                        Label("Couldn't Load Seasonal Anime", systemImage: "wifi.exclamationmark")
                    } description: {
                        Text("Try again later.")
                    } actions: {
                        Button("Retry") {
                            Task { await loadSeasonal() }
                        }
                    }
                } else if results.isEmpty {
                    ContentUnavailableView(
                        "No Seasonal Anime",
                        systemImage: "exclamationmark.magnifyingglass",
                        description: Text("I guess they stopped making anime")
                    )
                } else {
                    List {
                        Section(currentSeasonLabel) {
                            ForEach(results) { result in
                                seasonalRow(result)
                                    .swipeActions(edge: .leading) {
                                        if !trackedMalIds.contains(result.malId) {
                                            Button {
                                                addToTracking(result)
                                            } label: {
                                                Label("Track", systemImage: "plus.circle.fill")
                                            }
                                            .tint(.green)
                                        }
                                    }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .contentMargins(.bottom, 30, for: .scrollContent)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .title) {
                    HStack {
                        Text("Seasonal").bold().fixedSize()
                        Spacer()
                    }
                }
            }
            .task {
                if results.isEmpty {
                    await loadSeasonal()
                }
            }
            .refreshable {
                await loadSeasonal()
            }
            .alert("Episode Count Needed", isPresented: $showNoEpisodesAlert) {
                TextField("Episodes", value: $userEpisodesCount, format: .number)
                    #if os(iOS)
                    .keyboardType(.numberPad)
                    #endif

                Button("Add") {
                    confirmEpisodeCount()
                }

                Button("Cancel", role: .cancel) {
                    pendingAnime = nil
                }
            } message: {
                Text("It appears this Anime does not have an episode count. Please enter the number of episodes.")
            }
        }
    }


    private func seasonalRow(_ result: AnimeSearchResult) -> some View {
        HStack(spacing: 12) {
            AsyncImage(url: result.poster.flatMap { URL(string: $0) }) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .fill(.quaternary)
                    .overlay {
                        Image(systemName: "photo")
                            .foregroundStyle(.secondary)
                    }
            }
            .frame(width: 50, height: 70)
            .clipShape(RoundedRectangle(cornerRadius: 6))

            VStack(alignment: .leading, spacing: 2) {
                Text(result.displayTitle)
                    .lineLimit(2)

                Text("\(String(result.year)) • \(result.episodeCount) eps")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if let mediaTypeName = result.mediaTypeName {
                    Text(mediaTypeName)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            if trackedMalIds.contains(result.malId) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else if importingIds.contains(result.malId) {
                ProgressView()
            }
        }
    }


    private func loadSeasonal() async {
        isLoading = true
        loadFailed = false

        do {
            results = try await AnimeAPIController.shared.getSeasonalMal()
        } catch {
            loadFailed = true
        }

        isLoading = false
    }


    private func addToTracking(_ result: AnimeSearchResult) {
        guard !importingIds.contains(result.malId), !trackedMalIds.contains(result.malId) else { return }
        importingIds.insert(result.malId)

        Task {
            do {
                let anime = try await AnimeAPIController.shared.importAnime(by: result.malId, into: context)

                
                if anime.episodes == 0 {
                    importingIds.remove(result.malId)
                    pendingAnime = anime
                    userEpisodesCount = 12
                    showNoEpisodesAlert = true
                    return
                }

                finalizeTracking(for: anime, title: result.displayTitle)
            } catch {
                Haptics.error()
                presentToast(ToastValue(
                    icon: Image(systemName: "exclamationmark.triangle.fill"),
                    message: "Failed to add \(result.displayTitle)"
                ))
                importingIds.remove(result.malId)
            }
        }
    }

    private func confirmEpisodeCount() {
        guard let anime = pendingAnime else { return }
        anime.episodes = max(userEpisodesCount, 0)
        pendingAnime = nil
        finalizeTracking(for: anime, title: anime.shownTitle)
    }

    private func finalizeTracking(for anime: Anime, title: String) {
        // Overwrite
        if anime.trackedAnimes?.isEmpty ?? true {
            let tracked = TrackedAnime(anime: anime, statusName: "plan_to_watch")
            context.insert(tracked)
            try? context.save()
        }

        Haptics.success()
        presentToast(ToastValue(
            icon: Image(systemName: "checkmark.circle.fill"),
            message: "\(title) added"
        ))
    }


    private var currentSeasonLabel: String {
        let month = Calendar.current.component(.month, from: Date())
        let year = Calendar.current.component(.year, from: Date())

        let season: String
        switch month {
        case 1, 2, 3: season = "Winter"
        case 4, 5, 6: season = "Spring"
        case 7, 8, 9: season = "Summer"
        default: season = "Fall"
        }

        return "\(season) \(String(year))"
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Anime.self, TrackedAnime.self,
        configurations: config
    )

    return SeasonalForm()
        .modelContainer(container)
}
