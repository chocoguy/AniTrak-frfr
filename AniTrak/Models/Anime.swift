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
    
    var localAnimeId = UUID()
    var dbAnimeId: Int //from online DB
    var malAnimeId: Int? //from online DB
    
    var title: String
    var shownTitle: String
    var year: Int
    var episodes: Int
    var createdLocally: Bool

    
    
    var season: Season //Local
    var mediaType: MediaType //Local
    var originalSource: OriginalSource //Local
    var airDay: AirDay //Local
    
    
    //1 Anime tracked by many users
    @Relationship(inverse: \TrackedAnime.anime)
    var trackedAnimes: [TrackedAnime] = []
    
    
    //Many Animes <-> many Tags / Studios (inverse defined on Tag / Studio)
    var tags: [Tag]? = []
    var studios: [Studio]? = []
    
    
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
    
    var added: Date
    
    
    init(localAnimeId: UUID = UUID(), dbAnimeId: Int, malAnimeId: Int? = nil, title: String, shownTitle: String, year: Int, episodes: Int, createdLocally: Bool, season: Season, mediaType: MediaType, originalSource: OriginalSource, airDay: AirDay, trackedAnimes: [TrackedAnime]? = nil, tags: [Tag]? = nil, studios: [Studio]? = nil, titleShort: String? = nil, titleRomanized: String? = nil, titleKana: String? = nil, onAir: Date? = nil, offAir: Date? = nil, synopsis: String? = nil, reception: String? = nil, malScore: Float? = nil, malRank: Int? = nil, malWatching: Int? = nil, malCompleted: Int? = nil, malOnHold: Int? = nil, malDropped: Int? = nil, malPlanToWatch: Int? = nil, poster: String? = nil, episodeTime: Int? = nil, lastSynced: Date? = nil, pullCount: Int, lastModified: Date? = nil, added: Date) {
        self.localAnimeId = localAnimeId
        self.dbAnimeId = dbAnimeId
        self.malAnimeId = malAnimeId
        self.title = title
        self.shownTitle = title
        self.year = year
        self.episodes = episodes
        self.createdLocally = createdLocally
        self.season = season
        self.mediaType = mediaType
        self.originalSource = originalSource
        self.airDay = airDay
        self.trackedAnimes = trackedAnimes ?? []
        self.tags = tags
        self.studios = studios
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
