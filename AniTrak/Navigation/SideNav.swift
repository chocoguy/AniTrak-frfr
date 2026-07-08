//
//  SideNav.swift
//  AniTrak
//
// Created by Edgar Zarco on 7/6/26.
//

import SwiftUI

struct SideNav: View {

    @State private var selection: AppSection? = .track

    var body: some View {
        NavigationSplitView {
            List(AppSection.allCases, selection: $selection) { section in
                Label(section.title, systemImage: section.systemImage)
            }
            .navigationTitle("AniTrak")
        } detail: {
            if let selection {
                selection.destination
            } else {
                ContentUnavailableView(
                    "Select a form",
                    systemImage: "sidebar.left",
                    description: Text("Choose a form from the sidebar.")
                )
            }
        }
    }
}

#Preview {
    SideNav()
}
