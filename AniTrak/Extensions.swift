//
//  Extensions.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/4/26.
//

import Foundation
import SwiftUI
#if os(watchOS)
import WatchKit
#elseif canImport(UIKit)
import UIKit
#endif

extension Date {
    init?(yyyyMMdd: String) {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        guard let date = formatter.date(from: yyyyMMdd) else { return nil }
        self = date
    }
}

/// Haptic feedback for user actions. No-op on platforms without UIKit haptics (macOS).
enum Haptics {
    static func success() {
        #if os(watchOS)
        WKInterfaceDevice.current().play(.success)
        #elseif canImport(UIKit) && !os(tvOS)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
    }

    static func error() {
        #if os(watchOS)
        WKInterfaceDevice.current().play(.failure)
        #elseif canImport(UIKit) && !os(tvOS)
        UINotificationFeedbackGenerator().notificationOccurred(.error)
        #endif
    }
}

/// Shared watch-status → color mapping, used by list-row badges and the stats donut.
func ResolveStatusColor(status: String) -> Color {
    switch status {
    case "watching":
            .blue
    case "completed":
            .green
    case "on_hold":
            .yellow
    case "dropped":
            .red
    case "plan_to_watch":
            .orange
    default:
            .gray
    }
}
