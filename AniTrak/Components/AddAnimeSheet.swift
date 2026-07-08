//
//  AddAnimeSheet.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/4/26.
//

import SwiftUI
import SwiftData

enum AddTrackedAnimeMode {
    case onlineSearch
    case manualEntry
}

struct AddAnimeSheet: View {
    
    let addTracking: Bool
    
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    @State private var mode: AddTrackedAnimeMode = .onlineSearch

 
    var body: some View {
        NavigationStack {
            
            VStack(spacing: 0) {
                Picker("Add Method", selection: $mode) {
                    Text("Auto").tag(AddTrackedAnimeMode.onlineSearch)
                    Text("Manual").tag(AddTrackedAnimeMode.manualEntry)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.top)
                
                Divider().padding(.top, 8)
                
                Group {
                    switch mode {
                        
                    case .onlineSearch:
                        MalAnimeEntryView(addTracking: addTracking) {
                            dismiss()
                        }
                    case .manualEntry:
                        LocalAnimeEntryView(addTracking: addTracking) {
                            dismiss()
                        }
                    }
                    
                }
                .navigationTitle(addTracking ? "Add Tracked Anime" : "Add New Anime")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            dismiss()
                        }
                    }
                    
                }
            }
            
        }
    }

}
