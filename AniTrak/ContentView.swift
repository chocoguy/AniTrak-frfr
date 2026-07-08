//
//  ContentView.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/2/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        // Regular width (iPad full screen, Mac via Designed for iPad) gets the
        // sidebar; compact width (iPhone, narrow iPad Split View) gets tabs.
        if horizontalSizeClass == .regular {
            SideNav()
        } else {
            PhoneNav()
        }
    }
}

#Preview {
    ContentView()
}
