//
//  MobileColors.swift
//  daybook.
//
//  Created by Advita Rao on 12/26/26.
//

import SwiftUI

enum MobileColors {
    static let background = Color(hex: "#101013")
    static let surface = Color(hex: "#19191E")
    static let field = Color(hex: "#242027")
    static let grid = Color(hex: "#303036")
    static let muted = Color(hex: "#A99BA0")
    static let accent = Color(hex: "#B95760")
    static let pale = Color(hex: "#F4E9EC")
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(
            in: CharacterSet.alphanumerics.inverted
        )

        let value = UInt64(cleaned, radix: 16) ?? 0

        self.init(
            red: Double((value >> 16) & 255) / 255,
            green: Double((value >> 8) & 255) / 255,
            blue: Double(value & 255) / 255
        )
    }
}
