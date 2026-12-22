//
//  DaybookTypographyStore.swift
//  daybook.
//
//  Created by Advita Rao on 12/22/26.
//


import SwiftUI
import Combine

@MainActor
final class DaybookTypographyStore: ObservableObject {

    static let shared = DaybookTypographyStore()

    private let storageKey = "daybook.typography.settings"

    @Published var settings: DaybookTypography {
        didSet {
            save()
        }
    }

    private init() {

        if let data = UserDefaults.standard.data(
            forKey: "daybook.typography.settings"
        ),
        let saved = try? JSONDecoder().decode(
            DaybookTypography.self,
            from: data
        ) {
            settings = saved
        } else {
            settings = .standard
        }
    }

    func selectFont(_ style: DaybookFontStyle) {
        settings.fontStyle = style
    }

    func updateTextSize(_ size: Double) {
        settings.textSize = min(max(size, 11), 18)
    }

    func updateHeadingWeight(
        _ weight: DaybookHeadingWeight
    ) {
        settings.headingWeight = weight
    }

    func updateLetterSpacing(_ spacing: Double) {
        settings.letterSpacing = min(max(spacing, 0), 2)
    }

    func reset() {
        settings = .standard
    }

    private func save() {

        guard let data = try? JSONEncoder().encode(
            settings
        ) else {
            return
        }

        UserDefaults.standard.set(
            data,
            forKey: storageKey
        )
    }
}
