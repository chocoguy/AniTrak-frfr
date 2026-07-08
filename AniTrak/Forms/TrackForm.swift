//
//  TrackForm.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/4/26.
//

import SwiftUI
import SwiftData
import Toasts

struct TrackForm: View {
    
    @Environment(\.presentToast) var presentToast
    @Environment(\.modelContext) private var context
    @Query private var allTracked: [TrackedAnime]
    @State private var searchText = ""
    @State private var sortOption: TrackedSortOption = .lastWatched
    @State private var statusFilter: TrackedStatusFilter = .active
    @State private var addSheetShown: Bool = false

    private var visibleTracked: [TrackedAnime] {
        let filteredByStatus = allTracked.filter { tracked in
            !tracked.isDeleted && statusFilter.includes(tracked.statusName.lowercased())
        }

        let searched = searchText.isEmpty
            ? filteredByStatus
            : filteredByStatus.filter { tracked in
                let shownTitle = tracked.displayTitle
                let title = tracked.anime?.title ?? ""
                return shownTitle.localizedCaseInsensitiveContains(searchText) ||
                       title.localizedCaseInsensitiveContains(searchText)
            }

        // Apply sorting
        return searched.sorted { first, second in
            switch sortOption {
            case .lastWatched:
                return (first.lastWatched ?? .distantPast) > (second.lastWatched ?? .distantPast)
            case .shownTitle:
                return first.displayTitle < second.displayTitle
            case .progress:
                return (first.progress ?? 0) > (second.progress ?? 0)
            case .episodesWatched:
                return first.episodesWatched > second.episodesWatched
            }
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if visibleTracked.isEmpty {
                    emptyStateView
                } else {
                    List(visibleTracked) { tracked in
                        NavigationLink(value: tracked) {
                            TrackedAnimeListRow(currentTrackedAnime: tracked)
                        }
                        .swipeActions(edge: .leading){
                            if tracked.canIncrementEpisode {
                                Button {
                                    IncrementEpisode(tracked)
                                } label: {
                                    Label("Increment", systemImage: "plus.circle.fill")
                                }
                                .tint(.green)
                            }
                        }
                        .swipeActions(edge: .trailing){
                            if tracked.canIncrementEpisode {
                                Button {
                                    IncrementEpisode(tracked)
                                } label: {
                                    Label("Increment", systemImage: "plus.circle.fill")
                                }
                                .tint(.green)
                            }
                        }
                    }
                    .navigationDestination(for: TrackedAnime.self) { tracked in
                        EditTrackedAnimeForm(currentTrackedAnime: tracked)
                    }
                    .listStyle(.plain)
                }
            }
            .contentMargins(.bottom, 30, for: .scrollContent)
            .searchable(text: $searchText, prompt: "Search")
            .toolbar {

                ToolbarItem(placement: .title) {
                    HStack {
                        Text("Track").bold().fixedSize()
                        Spacer()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Filter", selection: $statusFilter) {
                            ForEach(TrackedStatusFilter.allCases) { filter in
                                Label(filter.rawValue, systemImage: filter.systemImage).tag(filter)
                            }
                        }
                    } label: {
                        Label("Filter", systemImage: statusFilter == .active
                            ? "line.3.horizontal.decrease.circle"
                            : "line.3.horizontal.decrease.circle.fill")
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Sort by", selection: $sortOption) {
                            Label("Recently Watched", systemImage: "clock").tag(TrackedSortOption.lastWatched)
                            Label("Title (A–Z)", systemImage: "textformat.abc").tag(TrackedSortOption.shownTitle)
                            Label("Progress", systemImage: "percent").tag(TrackedSortOption.progress)
                            Label("Episodes Watched", systemImage: "play.rectangle").tag(TrackedSortOption.episodesWatched)
                        }
                    } label: {
                        Label("Sort", systemImage: "arrow.up.arrow.down")
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        addSheetShown = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .buttonStyle(.glassProminent)
                    .tint(.accentColor)
                }
            }
            .sheet(isPresented: $addSheetShown) {
                AddAnimeSheet(addTracking: true).presentationDetents([.medium, .large])
            }
        }
    }
    
    @ViewBuilder
    private var emptyStateView: some View {
        if !searchText.isEmpty {
            ContentUnavailableView(
                "No Results",
                systemImage: "magnifyingglass",
                description: Text("Try a different search term.")
            )
        } else if statusFilter != .active && statusFilter != .all {
            ContentUnavailableView(
                "No \(statusFilter.rawValue) Anime",
                systemImage: "line.3.horizontal.decrease.circle",
                description: Text("Nothing matches this filter.")
            )
        } else {
            ContentUnavailableView(
                "No Tracked Anime",
                systemImage: "list.bullet",
                description: Text("Start tracking anime by tapping the + button.")
            )
        }
    }

    func IncrementEpisode(_ tracked: TrackedAnime) {
        tracked.incrementEpisode()
        try? context.save()
        Haptics.success()

        let completed = tracked.statusName == "completed"
        let toast = ToastValue(
            icon: Image(systemName: completed ? "checkmark.seal.fill" : "checkmark.circle.fill"),
            message: completed ? "\(tracked.displayTitle) Completed" : "Episode Incremented"
        )
        presentToast(toast)
    }

    enum TrackedSortOption: String, CaseIterable, Identifiable {
        case lastWatched = "Recently Watched"
        case shownTitle = "Title"
        case progress = "Progress"
        case episodesWatched = "Episodes Watched"

        var id: String { rawValue }
    }

    enum TrackedStatusFilter: String, CaseIterable, Identifiable {
        case active = "Active"
        case all = "All"
        case watching = "Watching"
        case planToWatch = "Plan to Watch"
        case onHold = "On Hold"
        case completed = "Completed"
        case dropped = "Dropped"

        var id: String { rawValue }

        var systemImage: String {
            switch self {
            case .active: "hourglass"
            case .all: "list.bullet"
            case .watching: "play.circle"
            case .planToWatch: "bookmark"
            case .onHold: "pause.circle"
            case .completed: "checkmark.seal"
            case .dropped: "xmark.circle"
            }
        }

        /// Whether a tracked anime with this (lowercased) status passes the filter.
        func includes(_ status: String) -> Bool {
            switch self {
            case .all:
                true
            case .active:
                status != "completed" && status != "dropped"
            case .watching:
                status == "watching"
            case .planToWatch:
                status == "plan_to_watch"
            case .onHold:
                status == "on_hold"
            case .completed:
                status == "completed"
            case .dropped:
                status == "dropped"
            }
        }
    }

}
