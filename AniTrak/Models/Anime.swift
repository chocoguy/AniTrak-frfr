//
//  Anime.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/3/26.
//


import SwiftData
import Foundation

@Model
final class Anime {

    var localAnimeId: UUID = UUID()
    var dbAnimeId: Int = 0 //from online DB (negative = created locally)
    var malAnimeId: Int? //from online DB

    var title: String = ""
    var shownTitle: String = ""
    var year: Int = 0
    var episodes: Int = 0
    var createdLocally: Bool = false

    // Used to be Relationships
    var seasonName: String = "unknown"
    var mediaTypeName: String = "unknown"
    var originalSourceName: String = "other"
    var airDayName: String = "unknown"
    var tags: [String] = []
    var studios: [String] = []

    //1 Anime tracked by many users (optional per CloudKit rules)
    @Relationship(inverse: \TrackedAnime.anime)
    var trackedAnimes: [TrackedAnime]? = []

    //OPTIONAL
    var titleShort: String?
    var titleRomanized: String?
    var titleKana: String?
    var onAir: Date?
    var offAir: Date?
    var synopsis: String?
    var reception: String?
    var malScore: Float?
    var malRank: Int?
    var malWatching: Int?
    var malCompleted: Int?
    var malOnHold: Int?
    var malDropped: Int?
    var malPlanToWatch: Int?
    var poster: String?
    var episodeTime: Int?
    var lastSynced: Date?
    var pullCount: Int = 0
    var lastModified: Date?

    var added: Date = Date()

    init(localAnimeId: UUID = UUID(), dbAnimeId: Int, malAnimeId: Int? = nil, title: String, shownTitle: String, year: Int, episodes: Int, createdLocally: Bool, season: String = "unknown", mediaType: String = "unknown", originalSource: String = "other", airDay: String = "unknown", tags: [String] = [], studios: [String] = [], titleShort: String? = nil, titleRomanized: String? = nil, titleKana: String? = nil, onAir: Date? = nil, offAir: Date? = nil, synopsis: String? = nil, reception: String? = nil, malScore: Float? = nil, malRank: Int? = nil, malWatching: Int? = nil, malCompleted: Int? = nil, malOnHold: Int? = nil, malDropped: Int? = nil, malPlanToWatch: Int? = nil, poster: String? = nil, episodeTime: Int? = nil, lastSynced: Date? = nil, pullCount: Int = 0, lastModified: Date? = nil, added: Date = Date()) {
        self.localAnimeId = localAnimeId
        self.dbAnimeId = dbAnimeId
        self.malAnimeId = malAnimeId
        self.title = title
        self.shownTitle = shownTitle
        self.year = year
        self.episodes = episodes
        self.createdLocally = createdLocally
        self.seasonName = season
        self.mediaTypeName = mediaType
        self.originalSourceName = originalSource
        self.airDayName = airDay
        self.tags = tags
        self.studios = studios
        self.trackedAnimes = []
        self.titleShort = titleShort
        self.titleRomanized = titleRomanized
        self.titleKana = titleKana
        self.onAir = onAir
        self.offAir = offAir
        self.synopsis = synopsis
        self.reception = reception
        self.malScore = malScore
        self.malRank = malRank
        self.malWatching = malWatching
        self.malCompleted = malCompleted
        self.malOnHold = malOnHold
        self.malDropped = malDropped
        self.malPlanToWatch = malPlanToWatch
        self.poster = poster
        self.episodeTime = episodeTime
        self.lastSynced = lastSynced
        self.pullCount = pullCount
        self.lastModified = lastModified
        self.added = added
    }
}


extension Anime {

    func updateEpisodeTotal(_ newTotal: Int) {
        episodes = max(newTotal, 0)
        lastModified = Date()

        for tracked in trackedAnimes ?? [] where !tracked.isDeleted {
            tracked.reconcileWithTotal()
        }
    }
}
