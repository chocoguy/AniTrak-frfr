//
//  MalAnimeEntryView.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/5/26.
//

import SwiftUI
import SwiftData
import Toasts

struct MalAnimeEntryView: View {

    @Environment(\.modelContext) private var context
    @Environment(\.presentToast) var presentToast

    let addTracking: Bool
    let onComplete: () -> Void

    @State private var searchText = ""
    @State private var results: [AnimeSearchResult] = []
    @State private var forceMalSearch = false
    @State private var isSearching = false
    @State private var isImporting = false
    @State private var errorMessage: String?
    
    @State private var showNoEpisodesAlert = false
    @State private var userEpisodesCount: Int = 12
    @State private var pendingAnime: Anime?

    @State private var searchTask: Task<Void, Never>?

    var body: some View {
        List {
            Section {
                Toggle("Force MAL Search", isOn: $forceMalSearch)
            }

            if let errorMessage {
                Section {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .font(.caption)
                }
            }

            Section {
                if isSearching {
                    HStack {
                        Spacer()
                        ProgressView()
                        Spacer()
                    }
                } else if results.isEmpty && !searchText.isEmpty {
                    Text("No results found")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(results) { result in
                        Button {
                            selectResult(result)
                        } label: {
                            resultRow(result)
                        }
                        .disabled(isImporting)
                    }
                }
            }
        }
        .searchable(text: $searchText, prompt: "Search anime...")
        .onChange(of: searchText) { _, newValue in
            scheduleSearch(query: newValue)
        }
        .onChange(of: forceMalSearch) { _, _ in
            scheduleSearch(query: searchText, debounce: false)
        }
        .overlay {
            if isImporting {
                ProgressView("Adding...")
                    .padding()
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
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


    private func resultRow(_ result: AnimeSearchResult) -> some View {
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
        }
    }

    private func scheduleSearch(query: String, debounce: Bool = true) {
        searchTask?.cancel()
        
        // Require at least 3 bytes (1 CJK character) before hitting the API;
        // below that, reset to a clean slate so stale results don't linger.
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard trimmed.lengthOfBytes(using: .utf8) >= 3 else {
            results = []
            isSearching = false
            return
        }

        searchTask = Task {
            if debounce {
                try? await Task.sleep(for: .milliseconds(2200))
                guard !Task.isCancelled else { return }
            }

            isSearching = true
            errorMessage = nil

            do {
                let fetched = forceMalSearch
                    ? try await AnimeAPIController.shared.searchForceMal(query: trimmed)
                    : try await AnimeAPIController.shared.search(query: trimmed)

                guard !Task.isCancelled else { return }
                results = fetched
            } catch is CancellationError {
                return
            } catch {
                guard !Task.isCancelled else { return }
                results = []
                errorMessage = "Search failed, Try again later."
            }

            isSearching = false
        }
    }

    private func selectResult(_ result: AnimeSearchResult) {
        guard !isImporting else { return }
        isImporting = true
        errorMessage = nil

        Task {
            do {
                let anime = try await AnimeAPIController.shared.importAnime(by: result.malId, into: context)

                if anime.episodes == 0 {
                    isImporting = false
                    pendingAnime = anime
                    userEpisodesCount = 12
                    showNoEpisodesAlert = true
                    return
                }

                finalizeImport(for: anime)
            } catch {
                isImporting = false
                Haptics.error()
                errorMessage = "Failed to add \"\(result.displayTitle)\". Please try again."
            }
        }
    }

    private func confirmEpisodeCount() {
        guard let anime = pendingAnime else { return }
        anime.episodes = max(userEpisodesCount, 0)
        pendingAnime = nil
        finalizeImport(for: anime)
    }

    private func finalizeImport(for anime: Anime) {
        if addTracking {
            createTrackedRecord(for: anime)
        }

        isImporting = false
        Haptics.success()
        presentToast(ToastValue(
            icon: Image(systemName: "checkmark.circle.fill"),
            message: addTracking ? "Now tracking \(anime.shownTitle)" : "\(anime.shownTitle) added"
        ))
        onComplete()
    }

    private func createTrackedRecord(for anime: Anime) {
        let tracked = TrackedAnime(anime: anime, statusName: "plan_to_watch")
        context.insert(tracked)
        try? context.save()
    }
}
