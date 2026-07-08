//
//  AppSection.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/6/26.
//

import SwiftUI

enum AppSection: String, CaseIterable, Identifiable {
    case track
    case stats
    case seasonal
    case library

    var id: AppSection { self }

    var title: String {
        switch self {
        case .track: "Track"
        case .stats: "Stats"
        case .seasonal: "Seasonal"
        case .library: "Library"
        }
    }

    var systemImage: String {
        switch self {
        case .track: "pencil.and.list.clipboard"
        case .stats: "chart.bar.fill"
        case .seasonal: Self.currentSeasonImage
        case .library: "books.vertical.fill"
        }
    }

    @ViewBuilder
    var destination: some View {
        switch self {
        case .track: TrackForm()
        case .stats: StatsForm()
        case .seasonal: SeasonalForm()
        case .library: LibraryForm()
        }
    }

    private static var currentSeasonImage: String {
        let currentMonth = Calendar.current.component(.month, from: Date())

        switch currentMonth {
        case 1, 2, 3:
            return "snowflake"
        case 4, 5, 6:
            return "leaf"
        case 7, 8, 9:
            return "sun.max"
        case 10, 11, 12:
            return "wind"
        default:
            return "sparkles"
        }
    }
}
