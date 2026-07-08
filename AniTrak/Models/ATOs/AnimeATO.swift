//
//  AnimeATO.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/3/26.
//


//! Not used

struct AnimeATO: Codable {
    
    let dbAnimeId: Int
    let malAnimeId: Int
    
    let title: String
    let year: Int
    let episodes: Int
    
    // Keys for relationships (will be used to lookup local objects)
    let seasonKey: String
    let mediaTypeKey: String
    let originalSourceKey: String
    let airDayKey: String?
    
    // Optional fields
    let studio: String?
    let onAir: String?
    let offAir: String?
    let synopsis: String?
    let malScore: Float?
    let malRank: Int?
    let genre: String?
    let poster: String?
    let episodeTime: Int?
    let lastSynced: String?
    let pullCount: Int
    let lastModified: String?
    
    enum CodingKeys: String, CodingKey {
        case dbAnimeId, malAnimeId
        case title, year, episodes
        case seasonKey = "SeasonKey"
        case mediaTypeKey = "MediaTypeKey"
        case originalSourceKey = "OriginalSourceKey"
        case airDayKey = "AirDayKey"
        case studio, onAir, offAir, synopsis
        case malScore, malRank, genre, poster, episodeTime
        case lastSynced, pullCount, lastModified
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.dbAnimeId = try container.decode(Int.self, forKey: .dbAnimeId)
        self.malAnimeId = try container.decode(Int.self, forKey: .malAnimeId)
        
        self.title = try container.decode(String.self, forKey: .title)
        self.year = try container.decode(Int.self, forKey: .year)
        self.episodes = try container.decode(Int.self, forKey: .episodes)
        
        self.seasonKey = try container.decode(String.self, forKey: .seasonKey)
        self.mediaTypeKey = try container.decode(String.self, forKey: .mediaTypeKey)
        self.originalSourceKey = try container.decode(String.self, forKey: .originalSourceKey)
        self.airDayKey = try container.decodeIfPresent(String.self, forKey: .airDayKey)
        
        self.studio = try container.decodeIfPresent(String.self, forKey: .studio)
        self.onAir = try container.decodeIfPresent(String.self, forKey: .onAir)
        self.offAir = try container.decodeIfPresent(String.self, forKey: .offAir)
        self.synopsis = try container.decodeIfPresent(String.self, forKey: .synopsis)
        self.malScore = try container.decodeIfPresent(Float.self, forKey: .malScore)
        self.malRank = try container.decodeIfPresent(Int.self, forKey: .malRank)
        self.genre = try container.decodeIfPresent(String.self, forKey: .genre)
        self.poster = try container.decodeIfPresent(String.self, forKey: .poster)
        self.episodeTime = try container.decodeIfPresent(Int.self, forKey: .episodeTime)
        self.lastSynced = try container.decodeIfPresent(String.self, forKey: .lastSynced)
        self.pullCount = try container.decode(Int.self, forKey: .pullCount)
        self.lastModified = try container.decodeIfPresent(String.self, forKey: .lastModified)
    }
}
