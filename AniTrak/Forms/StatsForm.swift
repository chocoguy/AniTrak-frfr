//
//  StatsForm.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/4/26.
//

import SwiftUI
import SwiftData
import Charts

struct StatsForm: View {

    @Query private var allTracked: [TrackedAnime]

    private var tracked: [TrackedAnime] {
        allTracked.filter { !$0.isDeleted }
    }

    var body: some View {
        NavigationStack {
            Group {
                if tracked.isEmpty {
                    ContentUnavailableView(
                        "No Stats Yet",
                        systemImage: "chart.bar",
                        description: Text("Track some anime and your stats will show up here.")
                    )
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            headlineCards
                            statusDonutCard

                            if !topGenres.isEmpty {
                                horizontalBarCard("Top Genres", data: topGenres)
                            }

                            if !mediaTypeCounts.isEmpty {
                                horizontalBarCard("Media Types", data: mediaTypeCounts)
                            }

                            if !decadeCounts.isEmpty {
                                verticalBarCard("By Release Decade", data: decadeCounts)
                            }

                            if !seasonCounts.isEmpty {
                                verticalBarCard("By Season", data: seasonCounts)
                            }

                            if !airDayCounts.isEmpty {
                                verticalBarCard("By Air Day", data: airDayCounts)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .contentMargins(.bottom, 30, for: .scrollContent)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .title) {
                    HStack {
                        Text("Stats").bold().fixedSize()
                        Spacer()
                    }
                }
            }
        }
    }


    private var headlineCards: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            statCard(title: "Tracked", value: "\(tracked.count)", systemImage: "list.bullet")
            statCard(title: "Episodes", value: "\(totalEpisodesWatched)", systemImage: "play.rectangle")
            statCard(title: "Time Watched", value: formattedTimeWatched, systemImage: "clock")
            statCard(title: "Mean Score", value: meanScoreLabel, systemImage: "star")
        }
    }

    private func statCard(title: String, value: String, systemImage: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: systemImage)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(value)
                .font(.title2.bold())
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var totalEpisodesWatched: Int {
        tracked.reduce(0) { $0 + $1.episodesWatched }
    }

    // Sum of timeWatched (minutes), falling back to episodesWatched × episode length.
    private var totalMinutesWatched: Int {
        tracked.reduce(0) { total, item in
            if let timeWatched = item.timeWatched {
                return total + timeWatched
            }
            if let episodeSeconds = item.anime?.episodeTime {
                return total + item.episodesWatched * (episodeSeconds / 60)
            }
            return total
        }
    }

    private var formattedTimeWatched: String {
        let minutes = totalMinutesWatched
        let days = minutes / 1440
        let hours = (minutes % 1440) / 60

        if days > 0 {
            return "\(days)d \(hours)h"
        }
        if hours > 0 {
            return "\(hours)h \(minutes % 60)m"
        }
        return "\(minutes)m"
    }

    private var meanScoreLabel: String {
        let scores = tracked.compactMap(\.yourScore)
        guard !scores.isEmpty else { return "—" }
        let mean = scores.reduce(0, +) / Float(scores.count)
        return String(format: "%.1f", mean)
    }


    // Raw status name + display label + count, in a fixed sensible order.
    private var statusCounts: [CategoryCount] {
        let grouped = Dictionary(grouping: tracked) { $0.statusName }
        let order = ["watching", "completed", "on_hold", "dropped", "plan_to_watch"]

        var counts = order.compactMap { name -> CategoryCount? in
            guard let items = grouped[name], !items.isEmpty else { return nil }
            return CategoryCount(name: name, label: prettify(name), count: items.count)
        }

        // Anything with a non-standard status still shows up
        for (name, items) in grouped where !order.contains(name) {
            counts.append(CategoryCount(name: name, label: prettify(name), count: items.count))
        }
        return counts
    }

    private var statusDonutCard: some View {
        chartCard("Watch Status") {
            Chart(statusCounts) { item in
                SectorMark(
                    angle: .value("Count", item.count),
                    innerRadius: .ratio(0.62),
                    angularInset: 1.5
                )
                .cornerRadius(4)
                .foregroundStyle(by: .value("Status", item.label))
            }
            .chartForegroundStyleScale(
                domain: statusCounts.map(\.label),
                range: statusCounts.map { ResolveStatusColor(status: $0.name) }
            )
            .chartLegend(position: .bottom, alignment: .center)
            .chartBackground { proxy in
                GeometryReader { geometry in
                    if let anchor = proxy.plotFrame {
                        let frame = geometry[anchor]
                        VStack(spacing: 2) {
                            Text("\(tracked.count)")
                                .font(.title.bold())
                                .monospacedDigit()
                            Text("Tracked")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .position(x: frame.midX, y: frame.midY)
                    }
                }
            }
            .frame(height: 260)
        }
    }


    private var topGenres: [CategoryCount] {
        var counts: [String: Int] = [:]
        for item in tracked {
            for tag in item.anime?.tags ?? [] {
                counts[tag, default: 0] += 1
            }
        }
        return counts
            .map { CategoryCount(name: $0.key, label: $0.key, count: $0.value) }
            .sorted { $0.count > $1.count }
            .prefix(8)
            .map { $0 }
    }

    private var mediaTypeCounts: [CategoryCount] {
        Dictionary(grouping: tracked) { $0.anime?.mediaTypeName ?? "unknown" }
            .map { CategoryCount(name: $0.key, label: prettify($0.key), count: $0.value.count) }
            .sorted { $0.count > $1.count }
    }

    private var decadeCounts: [CategoryCount] {
        let withYear = tracked.filter { ($0.anime?.year ?? 0) > 0 }
        return Dictionary(grouping: withYear) { (($0.anime?.year ?? 0) / 10) * 10 }
            .map { CategoryCount(name: "\($0.key)", label: "\($0.key)s", count: $0.value.count) }
            .sorted { $0.name < $1.name }
    }


    private var seasonCounts: [CategoryCount] {
        fixedOrderCounts(order: ["winter", "spring", "summer", "fall"]) { $0.anime?.seasonName ?? "unknown" }
    }

    private var airDayCounts: [CategoryCount] {
        fixedOrderCounts(order: ["monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"]) {
            $0.anime?.airDayName ?? "unknown"
        }
    }

    private func fixedOrderCounts(order: [String], key: (TrackedAnime) -> String) -> [CategoryCount] {
        let grouped = Dictionary(grouping: tracked, by: key)
        let counts = order.compactMap { name -> CategoryCount? in
            guard let items = grouped[name], !items.isEmpty else { return nil }
            return CategoryCount(name: name, label: prettify(name), count: items.count)
        }
        // A chart of one category says nothing
        return counts.count > 1 ? counts : []
    }


    private func horizontalBarCard(_ title: String, data: [CategoryCount]) -> some View {
        chartCard(title) {
            let maxCount = max(data.map(\.count).max() ?? 1, 1)
            VStack(alignment: .leading, spacing: 14) {
                ForEach(data) { item in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(item.label)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        HStack(spacing: 8) {
                            GeometryReader { proxy in
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.accentColor.gradient)
                                    .frame(width: max(proxy.size.width * CGFloat(item.count) / CGFloat(maxCount), 4))
                            }
                            .frame(height: 14)
                            Text("\(item.count)")
                                .font(.caption2.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    }

    private func verticalBarCard(_ title: String, data: [CategoryCount]) -> some View {
        chartCard(title) {
            Chart(data) { item in
                BarMark(
                    x: .value("Category", item.label),
                    y: .value("Count", item.count)
                )
                .cornerRadius(4)
                .foregroundStyle(Color.accentColor.gradient)
            }
            .chartXScale(domain: data.map(\.label))
            .frame(height: 180)
        }
    }

    private func chartCard<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
            content()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }


    private struct CategoryCount: Identifiable {
        let name: String
        let label: String
        let count: Int
        var id: String { name }
    }

    private func prettify(_ name: String) -> String {
        name.replacingOccurrences(of: "_", with: " ").capitalized
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Anime.self, TrackedAnime.self,
        configurations: config
    )
    let context = container.mainContext

    let seasons = ["winter", "spring", "summer", "fall"]
    let days = ["tuesday", "friday", "saturday"]
    let statuses = ["watching", "completed", "on_hold", "dropped", "plan_to_watch"]
    let tags = ["Action", "Comedy", "Drama", "Romance", "Mahou Shoujo"]

    let samples: [(String, Int, Int, String, Int, Float?, Int, Int, Int)] = [
        // title, year, episodes, mediaType, statusIdx, score, epsWatched, minutes, seasonIdx
        ("Cardcaptor Sakura", 1998, 70, "tv", 0, 9.0, 40, 1000, 1),
        ("Madoka Magica", 2011, 12, "tv", 1, 9.5, 12, 288, 0),
        ("Sailor Moon", 1992, 46, "tv", 1, 8.0, 46, 1104, 1),
        ("Your Name", 2016, 1, "movie", 1, nil, 1, 106, 2),
        ("Princess Tutu", 2002, 38, "tv", 2, 7.5, 10, 240, 3),
        ("Shugo Chara!", 2007, 51, "tv", 4, nil, 0, 0, 3),
    ]

    for (index, sample) in samples.enumerated() {
        let anime = Anime(
            dbAnimeId: index + 1,
            title: sample.0,
            shownTitle: sample.0,
            year: sample.1,
            episodes: sample.2,
            createdLocally: false,
            season: seasons[sample.8],
            mediaType: sample.3,
            originalSource: "manga",
            airDay: days[index % days.count],
            tags: Array(tags.shuffled().prefix(3))
        )
        context.insert(anime)

        let trackedAnime = TrackedAnime(
            anime: anime,
            statusName: statuses[sample.4],
            episodesWatched: sample.6,
            yourScore: sample.5,
            timeWatched: sample.7
        )
        context.insert(trackedAnime)
    }

    return StatsForm()
        .modelContainer(container)
}
