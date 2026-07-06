//
//  AnimeAPIController.swift
//  AniTrak
//
//  Created by Grok on 2026-07-05.
//  Controller for fetching anime data from the AniTrak API and translating it
//  into local SwiftData models.
//

import SwiftData
import Foundation

// MARK: - Lightweight Search Result (NOT persisted)

/// Lightweight, ephemeral model used for search results.
/// This is intentionally NOT a SwiftData @Model — it is cheap to create,
/// perfect for SwiftUI lists, and avoids polluting the local database
/// with anime the user only searched for.
struct AnimeSearchResult: Identifiable, Hashable, Sendable {
    let id: Int                    // Stable identifier (prefers malId, falls back to api animeId)
    let apiId: Int                 // The internal API id (use this to fetch full details)
    let malId: Int
    let title: String
    let titleShort: String?
    let titleRomanized: String?
    let year: Int
    let episodeCount: Int
    let poster: String?
    let mediaTypeName: String?
    let seasonName: String?
    let onAir: Date?
    let synopsis: String?          // Occasionally present in search results

    // Convenience for UI
    var displayTitle: String {
        titleShort ?? title
    }

    // Hashable / Identifiable conformance
    static func == (lhs: AnimeSearchResult, rhs: AnimeSearchResult) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// MARK: - API DTOs (matching the JSON structure from /search and /anime/{id})

struct APISeason: Decodable {
    let seasonId: Int
    let name: String
}

struct APIMediaType: Decodable {
    let mediaTypeId: Int
    let name: String
}

struct APIAirDay: Decodable {
    let airDayId: Int?
    let name: String
}

struct APIOriginalSource: Decodable {
    let originalSourceId: Int
    let name: String
}

struct APINSFW: Decodable {
    let nsfwId: Int
    let name: String
}

struct APIAnime: Decodable {
    let animeId: Int
    let malId: Int
    let title: String
    let titleShort: String?
    let titleRomanized: String?
    let titleKana: String?
    let year: Int
    let episodeCount: Int
    let airTime: String?
    let onAir: Date?
    let offAir: Date?
    let synopsis: String?
    let reception: String?
    let malScore: Float
    let malRank: Int
    let malWatching: Int
    let malCompleted: Int
    let malOnHold: Int
    let malDropped: Int
    let malPlanToWatch: Int
    let poster: String?
    let episodeLength: Int
    let lastSynced: Date?
    let lastModified: Date?
    let season: APISeason?
    let airDay: APIAirDay?
    let mediaType: APIMediaType?
    let originalSource: APIOriginalSource?
    let nsfw: APINSFW?
    let studios: [String]?
    let tags: [String]?
}

// MARK: - API Controller

actor AnimeAPIController {
    static let shared = AnimeAPIController()
    
    private let baseURL = URL(string: "http://localhost:5265/api/AniTrak/")!
    private let decoder: JSONDecoder
    
    private init() {
        self.decoder = Self.makeAPIDecoder()
    }
    
    // MARK: - Date Decoder
    private static func makeAPIDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let dateStr = try container.decode(String.self)
            
            let iso = ISO8601DateFormatter()
            if let date = iso.date(from: dateStr) {
                return date
            }
            
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = TimeZone(secondsFromGMT: 0)
            
            formatter.dateFormat = "yyyy-MM-dd"
            if let date = formatter.date(from: dateStr) {
                return date
            }
            
            formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
            if let date = formatter.date(from: dateStr) {
                return date
            }
            
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Unable to parse date string: \(dateStr)"
            )
        }
        return decoder
    }
    
    // MARK: - Mapping Helpers
    
    private func mapToSearchResult(_ api: APIAnime) -> AnimeSearchResult {
        let stableId = api.malId != 0 ? api.malId : api.animeId
        
        return AnimeSearchResult(
            id: stableId,
            apiId: api.animeId,
            malId: api.malId,
            title: api.title,
            titleShort: api.titleShort,
            titleRomanized: api.titleRomanized,
            year: api.year,
            episodeCount: api.episodeCount,
            poster: api.poster,
            mediaTypeName: api.mediaType?.name,
            seasonName: api.season?.name,
            onAir: api.onAir,
            synopsis: api.synopsis
        )
    }
    
    // MARK: - Fetch Methods
    
    /// Search anime by query. Returns lightweight `AnimeSearchResult` structs
    /// (never persisted). Ideal for search screens and lists.
    func search(query: String) async throws -> [AnimeSearchResult] {
        guard var components = URLComponents(url: baseURL.appendingPathComponent("anime/search"), resolvingAgainstBaseURL: true) else {
            throw URLError(.badURL)
        }
        components.queryItems = [URLQueryItem(name: "q", value: query)]
        
        guard let url = components.url else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            throw URLError(.badServerResponse)
        }
        
        let apiResults = try decoder.decode([APIAnime].self, from: data)
        return apiResults.map { mapToSearchResult($0) }
    }
    
    /// Fetch full anime details by the API's internal animeId.
    /// Use this when the user wants to view details or add to their library.
    func fetchAnime(by apiId: Int) async throws -> APIAnime {
        let url = baseURL.appendingPathComponent("anime/\(apiId)")
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            throw URLError(.badServerResponse)
        }
        
        return try decoder.decode(APIAnime.self, from: data)
    }
    
    // MARK: - Import / Translate to Local SwiftData Models
    
    /// Translates a full `APIAnime` (usually from detail endpoint) into a local `Anime`.
    /// Uses upsert logic: returns existing record if one with matching dbAnimeId or malId exists.
    func importAnime(from apiAnime: APIAnime, into context: ModelContext) throws -> Anime {
        
        // Upsert check
        let existingDescriptor: FetchDescriptor<Anime>
        if apiAnime.animeId != 0 {
            existingDescriptor = FetchDescriptor<Anime>(
                predicate: #Predicate { $0.dbAnimeId == apiAnime.animeId }
            )
        } else {
            existingDescriptor = FetchDescriptor<Anime>(
                predicate: #Predicate { $0.malAnimeId == apiAnime.malId }
            )
        }
        
        if let existing = try? context.fetch(existingDescriptor).first {
            return existing
        }
        
        // Resolve relationships
        let season = Season.findOrCreate(name: apiAnime.season?.name ?? "unknown", in: context)
        let mediaType = MediaType.findOrCreate(name: apiAnime.mediaType?.name ?? "unknown", in: context)
        let originalSource = OriginalSource.findOrCreate(name: apiAnime.originalSource?.name ?? "other", in: context)
        let airDay = AirDay.findOrCreate(name: apiAnime.airDay?.name ?? "unknown", in: context)
        
        var resolvedTags: [Tag] = []
        for name in apiAnime.tags ?? [] {
            resolvedTags.append(Tag.findOrCreate(name: name, in: context))
        }
        
        var resolvedStudios: [Studio] = []
        for name in apiAnime.studios ?? [] {
            resolvedStudios.append(Studio.findOrCreate(name: name, in: context))
        }
        
        // Filter bad placeholder dates
        let validOnAir: Date? = apiAnime.onAir.flatMap {
            Calendar.current.component(.year, from: $0) > 1900 ? $0 : nil
        }
        let validOffAir: Date? = apiAnime.offAir.flatMap {
            Calendar.current.component(.year, from: $0) > 1900 ? $0 : nil
        }
        
        let localAnime = Anime(
            dbAnimeId: apiAnime.animeId,
            malAnimeId: apiAnime.malId,
            title: apiAnime.title,
            shownTitle: apiAnime.titleShort ?? apiAnime.title,
            year: apiAnime.year,
            episodes: apiAnime.episodeCount,
            createdLocally: false,
            season: season,
            mediaType: mediaType,
            originalSource: originalSource,
            airDay: airDay,
            tags: resolvedTags.isEmpty ? nil : resolvedTags,
            studios: resolvedStudios.isEmpty ? nil : resolvedStudios,
            titleShort: apiAnime.titleShort,
            titleRomanized: apiAnime.titleRomanized,
            titleKana: apiAnime.titleKana,
            onAir: validOnAir,
            offAir: validOffAir,
            synopsis: apiAnime.synopsis,
            reception: apiAnime.reception,
            malScore: apiAnime.malScore > 0 ? apiAnime.malScore : nil,
            malRank: apiAnime.malRank > 0 ? apiAnime.malRank : nil,
            malWatching: apiAnime.malWatching > 0 ? apiAnime.malWatching : nil,
            malCompleted: apiAnime.malCompleted > 0 ? apiAnime.malCompleted : nil,
            malOnHold: apiAnime.malOnHold > 0 ? apiAnime.malOnHold : nil,
            malDropped: apiAnime.malDropped > 0 ? apiAnime.malDropped : nil,
            malPlanToWatch: apiAnime.malPlanToWatch > 0 ? apiAnime.malPlanToWatch : nil,
            poster: apiAnime.poster,
            episodeTime: apiAnime.episodeLength > 0 ? apiAnime.episodeLength : nil,
            lastSynced: apiAnime.lastSynced,
            pullCount: 0,
            lastModified: apiAnime.lastModified,
            added: Date()
        )
        
        context.insert(localAnime)
        return localAnime
    }
    
    // MARK: - High-Level Convenience Methods
    
    /// Fetch full details for a search result and import it into the local database.
    /// This is the recommended way to "add from search results".
    func importFromSearchResult(_ searchResult: AnimeSearchResult, into context: ModelContext) async throws -> Anime {
        // If we already have a good apiId, use it. Otherwise fall back to malId (not ideal but works if API supports it)
        let apiIdToFetch = searchResult.apiId != 0 ? searchResult.apiId : searchResult.malId
        
        let fullDetail = try await fetchAnime(by: apiIdToFetch)
        let localAnime = try importAnime(from: fullDetail, into: context)
        try context.save()
        return localAnime
    }
    
    /// Import a specific anime by its API id (full detail endpoint).
    /// Use this when you already know the internal id.
    func importAnime(by apiId: Int, into context: ModelContext) async throws -> Anime {
        let apiAnime = try await fetchAnime(by: apiId)
        let local = try importAnime(from: apiAnime, into: context)
        try context.save()
        return local
    }
}
