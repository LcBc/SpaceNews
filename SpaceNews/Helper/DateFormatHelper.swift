//
//  DateFormatHelper.swift
//  SpaceNews
//
//  Created by Luis Barrios on 7/2/26.
//

import Foundation

enum DateFormatHelper {

    private static let iso8601WithFractional: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [
            .withInternetDateTime,
            .withFractionalSeconds
        ]
        return formatter
    }()

    private static let iso8601WithoutFractional: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    private static let displayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter
    }()

    static func formatDate(_ iso8601: String) -> String {
        if let date = iso8601WithFractional.date(
            from: iso8601
        ) ?? iso8601WithoutFractional.date(
            from: iso8601
        ) {
            return displayFormatter.string(
                from: date
            )
        }
        return iso8601
    }
}
