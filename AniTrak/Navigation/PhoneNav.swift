//
//  PhoneNav.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/6/26.
//


import SwiftUI

struct PhoneNav: View {
    var body: some View {
        TabView {
            ForEach(AppSection.allCases) { section in
                Tab(section.title, systemImage: section.systemImage) {
                    section.destination
                }
            }
        }
    }
}

#Preview {
    PhoneNav()
}
