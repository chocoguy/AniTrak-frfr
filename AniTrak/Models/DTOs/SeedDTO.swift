//
//  SeedDTO.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/3/26.
//

import Foundation


struct AirDaySeed: Decodable {
    let localAirDayId: UUID
    let dbAirDayId: Int
    let name: String
}

struct MediaTypeSeed: Decodable {
    
    let localMediaTypeId: UUID
    let dbMediaTypeId: Int
    let name: String }
struct SeasonSeed: Decodable {
    let localSeasonId: UUID
    let dbSeasonId: Int
    let name: String }
struct OriginalSourceSeed: Decodable {
    let localOriginalSourceId: UUID
    let dbOriginalSourceId: Int
    let name: String }
struct TagSeed: Decodable {
    let localTagId: UUID
    let dbTagId: Int
    let name: String }
struct WatchStatusSeed: Decodable {
    let localWatchStatusId: UUID
    let name: String }
struct StudioSeed: Decodable {
    let localStudioId: UUID
    let dbStudioId: Int
    let name: String }

struct AnimeSeed: Decodable {
    let localAnimeId: UUID
    let dbAnimeId: Int
    let malAnimeId: Int?
    let title: String
    let shownTitle: String
    let year: Int
    let episodes: Int
    let createdLocally: Bool
    let seasonKey: String
    let mediaTypeKey: String
    let originalSourceKey: String
    let airDayKey: String
    
    let tagKeys: [String]?
    let studioKeys: [String]?
    
    // Optionals
    let titleShort: String?
    let titleRomanized: String?
    let titleKana: String?
    let onAir: Date?
    let offAir: Date?
    let synopsis: String?
    let reception: String?
    let malScore: Float?
    let malRank: Int?
    let malWatching: Int?
    let malCompleted: Int?
    let malOnHold: Int?
    let malDropped: Int?
    let malPlanToWatch: Int?
    let poster: String?
    let episodeTime: Int?
    let lastSynced: Date?
    let pullCount: Int
    let lastModified: Date?
}

struct TrackedAnimeSeed: Decodable {
    let localTrackedAnimeId: UUID
    let animeKey: String
    let watchStatusKey: String
    
    let startedWatching: Date?
    let stoppedWatching: Date?
    let lastWatched: Date?
    let episodesWatched: Int?
    let lastModified: Date
    let isDeleted: Bool
    let progress: Float?
    let timeWatched: Int?
}
