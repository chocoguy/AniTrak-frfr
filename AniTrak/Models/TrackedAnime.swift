//
//  TrackedAnime.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/3/26.
//

import SwiftData
import Foundation

@Model
final class TrackedAnime {
    
    var localTrackedAnimeId = UUID()

    
    // REQUIRED relationships
    var anime: Anime
    var watchStatus: WatchStatus
    
    var episodesWatched: Int
    
    // Optional fields
    var startedWatching: Date?
    var stoppedWatching: Date?
    var lastWatched: Date?
    var lastModified: Date?
    var isDeleted: Bool = false
    var yourScore: Float?
    var progress: Float?
    var timeWatched: Int?
    
    init(localTrackedAnimeId: UUID = UUID(), anime: Anime, watchStatus: WatchStatus, episodesWatched: Int, startedWatching: Date? = nil, stoppedWatching: Date? = nil, lastWatched: Date? = nil, lastModified: Date? = nil, isDeleted: Bool, yourScore: Float? = nil, progress: Float? = nil, timeWatched: Int? = nil) {
        self.localTrackedAnimeId = localTrackedAnimeId
        self.anime = anime
        self.watchStatus = watchStatus
        self.episodesWatched = episodesWatched
        self.startedWatching = startedWatching
        self.stoppedWatching = stoppedWatching
        self.lastWatched = lastWatched
        self.lastModified = lastModified
        self.isDeleted = isDeleted
        self.yourScore = yourScore
        self.progress = progress
        self.timeWatched = timeWatched
    }
    
}
