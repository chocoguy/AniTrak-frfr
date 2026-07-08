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
    
    private var anime: Anime? { currentTrackedAnime.anime }

    var body: some View {
        if let posterString = anime?.poster,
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
                        Text(currentTrackedAnime.displayTitle)
                            .font(.headline)
                            .lineLimit(2)
                            .bold()

            Text("\(anime?.seasonName ?? "unknown") \((anime?.year ?? 0).formatted(.number.grouping(.never)))")
                .font(.caption.weight(.semibold))


            Text("EP \(currentTrackedAnime.episodesWatched)/\(currentTrackedAnime.episodesTotal)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                        HStack(spacing: 8) {
                                Text(currentTrackedAnime.statusName.capitalized.replacingOccurrences(of: "_", with: " "))
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(ResolveStatusColor(status: currentTrackedAnime.statusName).opacity(0.15))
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
                .fill(.quaternary)
                .overlay {
                    Image("AniTrakGenericTem")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .foregroundStyle(.secondary)
                }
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
        poster: "https://cdn.myanimelist.net/images/anime/11/55225l.jpg"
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

    return
        TrackedAnimeListRow(currentTrackedAnime: trackedAnime)
            .modelContainer(container)
}
