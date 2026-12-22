//
//  DaybookThemeStore.swift
//  daybook.
//
//  Created by Advita Rao on 12/21/26.
//


import SwiftUI
import Combine

@MainActor
final class DaybookThemeStore: ObservableObject {

    static let shared = DaybookThemeStore()

    private let storageKey = "daybook.appearance.theme"

    @Published var currentTheme: DaybookTheme {
        didSet {
            saveTheme()
        }
    }

    private init() {

        if let data = UserDefaults.standard.data(
            forKey: "daybook.appearance.theme"
        ),
        let savedTheme = try? JSONDecoder().decode(
            DaybookTheme.self,
            from: data
        ) {
            currentTheme = savedTheme
        } else {
            currentTheme = .noir
        }
    }

    func selectTheme(_ theme: DaybookTheme) {
        currentTheme = theme
    }

    func updateAccent(_ hex: String) {
        currentTheme.accent = hex
    }

    func resetTheme() {
        currentTheme = .noir
    }

    private func saveTheme() {

        guard let data = try? JSONEncoder().encode(
            currentTheme
        ) else {
            return
        }

        UserDefaults.standard.set(
            data,
            forKey: storageKey
        )
    }
}
