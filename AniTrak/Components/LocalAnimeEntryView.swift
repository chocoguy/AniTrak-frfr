//
//  LocalAnimeEntryView.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/5/26.
//

import SwiftUI
import SwiftData
import Toasts

struct LocalAnimeEntryView: View {

    @Environment(\.modelContext) private var context
    @Environment(\.presentToast) var presentToast

    let addTracking: Bool
    let onComplete: () -> Void

    @State private var title = ""
    @State private var year = Calendar.current.component(.year, from: Date())
    @State private var episodes = 12
    @State private var seasonName = "unknown"
    @State private var mediaTypeName = "unknown"
    @State private var originalSourceName = "other"
    @State private var airDayName = "unknown"
    @State private var errorMessage: String?

    var body: some View {
        Form {
            Section("Basic Information") {
                TextField("Title", text: $title)
                Stepper("Year: \(String(year))", value: $year, in: 1950...2035)
                Stepper("Episodes: \(episodes)", value: $episodes, in: 0...300)
            }

            Section("Details") {
                namePicker("Season", selection: $seasonName, options: LookupOptions.seasons)
                namePicker("Media Type", selection: $mediaTypeName, options: LookupOptions.mediaTypes)
                namePicker("Original Source", selection: $originalSourceName, options: LookupOptions.originalSources)
                namePicker("Air Day", selection: $airDayName, options: LookupOptions.airDays)
            }

            if let errorMessage {
                Section {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .font(.caption)
                }
            }

            Section {
                Button(addTracking ? "Save & Track" : "Save Anime") {
                    saveAnime()
                }
                .frame(maxWidth: .infinity)
                .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
    }

    private func namePicker(_ label: String, selection: Binding<String>, options: [String]) -> some View {
        let allOptions = options.contains(selection.wrappedValue)
            ? options
            : [selection.wrappedValue] + options

        return Picker(label, selection: selection) {
            ForEach(allOptions, id: \.self) { name in
                Text(name.replacingOccurrences(of: "_", with: " ").capitalized).tag(name.replacingOccurrences(of: "_", with: " ").capitalized)
            }
        }
    }

    private func saveAnime() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespaces)
        guard !trimmedTitle.isEmpty else { return }

        let anime = Anime(
            dbAnimeId: -Int(Date().timeIntervalSince1970),
            title: trimmedTitle,
            shownTitle: trimmedTitle,
            year: year,
            episodes: episodes,
            createdLocally: true,
            season: seasonName,
            mediaType: mediaTypeName,
            originalSource: originalSourceName,
            airDay: airDayName
        )
        context.insert(anime)

        if addTracking {
            let tracked = TrackedAnime(anime: anime, statusName: "plan_to_watch")
            context.insert(tracked)
        }

        do {
            try context.save()
            Haptics.success()
            presentToast(ToastValue(
                icon: Image(systemName: "checkmark.circle.fill"),
                message: addTracking ? "Now tracking \(anime.shownTitle)" : "\(anime.shownTitle) added"
            ))
            onComplete()
        } catch {
            Haptics.error()
            errorMessage = "Failed to save anime. Please try again."
        }
    }
}
