//
//  Extensions.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/4/26.
//

import Foundation

extension Date {
    init?(yyyyMMdd: String) {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        guard let date = formatter.date(from: yyyyMMdd) else { return nil }
        self = date
    }
}
