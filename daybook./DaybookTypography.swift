//
//  DaybookTypography.swift
//  daybook.
//
//  Created by Advita Rao on 12/22/26.
//


import SwiftUI

// MARK: - Font Styles

enum DaybookFontStyle: String, Codable, CaseIterable, Identifiable {

    case modern = "Modern"
    case rounded = "Rounded"
    case editorial = "Editorial"
    case developer = "Developer"

    var id: String { rawValue }

    var design: Font.Design {
        switch self {
        case .modern:
            return .default
        case .rounded:
            return .rounded
        case .editorial:
            return .serif
        case .developer:
            return .monospaced
        }
    }

    var description: String {
        switch self {
        case .modern:
            return "Clean and timeless"
        case .rounded:
            return "Soft and approachable"
        case .editorial:
            return "Elegant and sophisticated"
        case .developer:
            return "Structured and minimal"
        }
    }
}

// MARK: - Heading Weight

enum DaybookHeadingWeight: String, Codable, CaseIterable, Identifiable {

    case regular = "Regular"
    case medium = "Medium"
    case semibold = "Semibold"
    case bold = "Bold"

    var id: String { rawValue }

    var weight: Font.Weight {
        switch self {
        case .regular:
            return .regular
        case .medium:
            return .medium
        case .semibold:
            return .semibold
        case .bold:
            return .bold
        }
    }
}

// MARK: - Typography Settings

struct DaybookTypography: Codable, Equatable {

    var fontStyle: DaybookFontStyle = .modern

    var textSize: Double = 13

    var headingWeight: DaybookHeadingWeight = .semibold

    var letterSpacing: Double = 0

    static let standard = DaybookTypography()

    func font(
        size: CGFloat,
        weight: Font.Weight = .regular
    ) -> Font {

        .system(
            size: size,
            weight: weight,
            design: fontStyle.design
        )
    }

    func heading(size: CGFloat) -> Font {

        font(
            size: size,
            weight: headingWeight.weight
        )
    }

    var bodyFont: Font {

        font(size: CGFloat(textSize))
    }
}
