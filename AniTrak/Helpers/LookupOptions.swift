//
//  LookupOptions.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/3/26.
//

import Foundation

enum LookupOptions {

    static let seasons = ["unknown", "winter", "spring", "summer", "fall"]

    static let mediaTypes = ["unknown", "tv", "ova", "movie", "special", "ona", "music"]

    static let originalSources = [
        "other", "original", "manga", "4_koma_Manga", "web_manga", "digital_manga",
        "novel", "light_novel", "visual_novel", "game", "card_game", "book",
        "picture_book", "radio", "music",
    ]

    static let airDays = [
        "unknown", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday",
    ]

    static let watchStatuses = ["watching", "completed", "on_hold", "dropped", "plan_to_watch"]
}
