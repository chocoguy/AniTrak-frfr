//
//  TrackedAnimeListRow.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/4/26.
//

import SwiftUI
import SwiftData

struct TrackedAnimeListRow: View {
    
    let currentTrackedAnime: TrackedAnime
    
    var body: some View {
        if let posterString = currentTrackedAnime.anime.poster,
                       let url = URL(string: posterString) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            case .failure:
                                placeholderImage
                            case .empty:
                                ProgressView()
                            @unknown default:
                                placeholderImage
                            }
                        }
                        .frame(width: 122, height: 183)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    } else {
                        placeholderImage
                            .frame(width: 122, height: 183)
                    }
        
        
        VStack(alignment: .leading, spacing: 4) {
                        Text(currentTrackedAnime.anime.title)
                            .font(.headline)
                            .lineLimit(2)
                            .bold()
            
            Text("\(currentTrackedAnime.anime.season.name) \(currentTrackedAnime.anime.year.formatted(.number.grouping(.never)))")
                .font(.caption.weight(.semibold))
            
            
            Text("EP \(currentTrackedAnime.episodesWatched)/\(currentTrackedAnime.anime.episodes)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                        
                        HStack(spacing: 8) {
                                // Status badge
                                Text(currentTrackedAnime.watchStatus.name.capitalized.replacingOccurrences(of: "_", with: " "))
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(ResolveStatusColor(status: currentTrackedAnime.watchStatus.name).opacity(0.15))
                                    .foregroundStyle(.tint)
                                    .clipShape(Capsule())
                            }
            
            
            if let progress = currentTrackedAnime.progress {
                                ProgressView(value: progress)
                                    .tint(.accentColor)
                            }
                        
                    }
        
        Spacer()
            .padding(.vertical, 4)
    }
    
    
    
    private var placeholderImage: some View {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.gray.opacity(0.3))
                .overlay {
                    Image("AniTrakGenericTem")
                        .foregroundStyle(.secondary)
                }
        }
    
    
    func ResolveStatusColor(status: String) -> Color {
        switch status {
        case "watching":
                .blue
        case "completed":
                .green
        case "on_hold":
                .yellow
        case "dropped":
                .red
        case "plan_to_watch":
                .orange
        default:
                .gray
        }
    }
        
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Anime.self, AirDay.self, Season.self, MediaType.self, OriginalSource.self, TrackedAnime.self, WatchStatus.self,
        configurations: config
    )
    let context = container.mainContext

    let airDay = AirDay(name: "friday", animes: [])
    let watchStatus = WatchStatus(name: "watching", trackedAnimes: [])
    let season = Season(name: "winter", animes: [])
    let mediaType = MediaType(name: "tv", animes: [])
    let originalSource = OriginalSource(name: "original", animes: [])
    context.insert(airDay)
    context.insert(watchStatus)
    context.insert(season)
    context.insert(mediaType)
    context.insert(originalSource)

    let anime = Anime(
        dbAnimeId: 1,
        malAnimeId: 9756,
        title: "Mahou Shoujo Madoka★Magica",
        shownTitle:  "Mahou Shoujo Madoka★Magica",
        year: 2011,
        episodes: 12,
        createdLocally: false,
        season: season,
        mediaType: mediaType,
        originalSource: originalSource,
        airDay: airDay,
        poster: "https://cdn.myanimelist.net/images/anime/11/55225l.jpg",
        pullCount: 0,
        added: Date()
    )
    context.insert(anime)

    let trackedAnime = TrackedAnime(
        anime: anime,
        watchStatus: watchStatus,
        episodesWatched: 8,
        startedWatching: Date(yyyyMMdd: "2026-06-16"),
        lastWatched: Date(yyyyMMdd: "2026-06-25"),
        isDeleted: false,
        progress: 8.0 / 12.0,
        timeWatched: 192
    )
    context.insert(trackedAnime)

    return
        TrackedAnimeListRow(currentTrackedAnime: trackedAnime)
            .modelContainer(container)
}
