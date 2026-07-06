//
//  EditTrackedAnimeForm.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/4/26.
//

import SwiftUI

struct EditTrackedAnimeForm: View {
    
    let currentTrackedAnime: TrackedAnime
    
    var body: some View {
        ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(currentTrackedAnime.anime.title)
                            .font(.largeTitle.bold())
                        
                        if let synopsis = currentTrackedAnime.anime.synopsis {
                            Text(synopsis)
                                .font(.body)
                        }
                        
                        // Add more fields here later (score, studio, tags, etc.)
                    }
                    .padding()
                }
                .navigationTitle(currentTrackedAnime.anime.title)
                .navigationBarTitleDisplayMode(.inline)
            }
}


