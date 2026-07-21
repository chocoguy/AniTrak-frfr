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

    var localTrackedAnimeId: UUID = UUID()

    var anime: Anime?

    var statusName: String = "plan_to_watch"

    var episodesWatched: Int = 0

    // Optional fields
    var startedWatching: Date?
    var stoppedWatching: Date?
    var lastWatched: Date?
    var lastModified: Date?
    var isDeleted: Bool = false
    var yourScore: Float?
    var progress: Float?
    var timeWatched: Int?

    init(localTrackedAnimeId: UUID = UUID(), anime: Anime, statusName: String = "plan_to_watch", episodesWatched: Int = 0, startedWatching: Date? = nil, stoppedWatching: Date? = nil, lastWatched: Date? = nil, lastModified: Date? = nil, isDeleted: Bool = false, yourScore: Float? = nil, progress: Float? = nil, timeWatched: Int? = nil) {
        self.localTrackedAnimeId = localTrackedAnimeId
        self.anime = anime
        self.statusName = statusName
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


//Helpers

extension TrackedAnime {

    var displayTitle: String {
        anime?.shownTitle ?? "Unknown"
    }
    
    //0 means unknown
    var episodesTotal: Int {
        anime?.episodes ?? 0
    }
}


extension TrackedAnime {

    var canIncrementEpisode: Bool {
        !isDeleted && (episodesTotal == 0 || episodesWatched < episodesTotal)
    }

    
    func incrementEpisode() {
        guard canIncrementEpisode else { return }

        episodesWatched += 1
        lastWatched = Date()
        
        
        if startedWatching == nil {
            startedWatching = Date()
        }
        
        //Return the minutes
        if let episodeSeconds = anime?.episodeTime {
            timeWatched = (timeWatched ?? 0) + episodeSeconds / 60
        }

        if episodesTotal > 0 && episodesWatched >= episodesTotal {
            statusName = "completed"
            stoppedWatching = Date()
        } else {
            statusName = "watching"
            stoppedWatching = nil
        }

        refreshProgress()
        lastModified = Date()
    }
    
    

    func markOnHold() {
        statusName = "on_hold"
        lastModified = Date()
    }

    func markDropped() {
        statusName = "dropped"
        stoppedWatching = Date()
        lastModified = Date()
    }
    
    

    func instaComplete() {
        
        if episodesTotal > 0 {
            if let episodeSeconds = anime?.episodeTime, episodesTotal > episodesWatched {
                timeWatched = (timeWatched ?? 0) + (episodesTotal - episodesWatched) * episodeSeconds / 60
            }
            episodesWatched = episodesTotal
        }

        if startedWatching == nil {
            startedWatching = Date()
        }
        
        lastWatched = Date()
        stoppedWatching = Date()
        statusName = "completed"
        refreshProgress()
        lastModified = Date()
    }

    func rewatch() {
        episodesWatched = 0
        statusName = "watching"
        startedWatching = Date()
        stoppedWatching = nil
        refreshProgress()
        lastModified = Date()
    }

    /// Re-derives progress and status after the anime's total episode count
    /// changes. Reopens a completed record when newly-added episodes push the
    /// total past what has already been watched.
    func reconcileWithTotal() {
        let total = episodesTotal

        // A newly-known finite total can be lower than what was watched.
        if total > 0 && episodesWatched > total {
            episodesWatched = total
        }

        if total > 0 && episodesWatched >= total && episodesWatched > 0 {
            statusName = "completed"
            if stoppedWatching == nil {
                stoppedWatching = Date()
            }
        } else if statusName == "completed" {
            // More episodes exist than we've watched — resume watching.
            statusName = "watching"
            stoppedWatching = nil
        }

        refreshProgress()
        lastModified = Date()
    }

    private func refreshProgress() {
        progress = episodesTotal > 0
            ? Float(episodesWatched) / Float(episodesTotal)
            : nil
    }
    
}
