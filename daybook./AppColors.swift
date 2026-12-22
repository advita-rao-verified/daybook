//
//  AppColors.swift
//  daybook.
//
//  Created by Advita Rao on 11/18/26.
//


import SwiftUI

extension Color {
    init(hex: String) {
        let number = Int(
            hex.replacingOccurrences(of: "#", with: ""),
            radix: 16
        ) ?? 0

        self.init(
            .sRGB,
            red: Double((number >> 16) & 255) / 255,
            green: Double((number >> 8) & 255) / 255,
            blue: Double(number & 255) / 255,
            opacity: 1
        )
    }
}

@MainActor
enum Noir {

    private static var theme: DaybookTheme {
        DaybookThemeStore.shared.currentTheme
    }

    static var background: Color {
        Color(hex: theme.background)
    }

    static var surface: Color {
        Color(hex: theme.surface)
    }

    static var field: Color {
        Color(hex: theme.field)
    }

    static var grid: Color {
        Color(hex: theme.grid)
    }

    static var muted: Color {
        Color(hex: theme.muted)
    }

    static var accent: Color {
        Color(hex: theme.accent)
    }

    static var pale: Color {
        Color(hex: theme.pale)
    }
}
struct TaskShade: Identifiable {
    let name: String
    let hex: String

    var id: String { hex }
    var color: Color { Color(hex: hex) }
}

enum TaskPalette {
    static let colors: [TaskShade] = [
        .init(name: "Black Cherry", hex: "#471C26"),
        .init(name: "Dark Wine", hex: "#6E2936"),
        .init(name: "Burgundy", hex: "#963F4D"),
        .init(name: "Dusty Rose", hex: "#B95760"),
        .init(name: "Rosewood", hex: "#D58A8F"),
        .init(name: "Blush", hex: "#E8B5B4"),
        .init(name: "Plum", hex: "#4D303C"),
        .init(name: "Mave", hex: "#73505D"),
        .init(name: "Orchid", hex: "#9D7582"),
        .init(name: "Rose Mauve", hex: "#C39AA5"),
        .init(name: "Soft Pink", hex: "#E0C2CA"),
        .init(name: "Petal", hex: "#F0DDE0"),
        .init(name: "Espresso", hex: "#6C4933"),
        .init(name: "Caramel", hex: "#946A45"),
        .init(name: "Muted Gold", hex: "#B68C62"),
        .init(name: "Champagne", hex: "#D5B38C"),
        .init(name: "Forest", hex: "#505C46"),
        .init(name: "Sage", hex: "#718166"),
        .init(name: "Eucalyptus", hex: "#94A485"),
        .init(name: "Pistachio", hex: "#B9C5A8"),
        .init(name: "Taupe", hex: "#625848"),
        .init(name: "Stone", hex: "#8B806D"),
        .init(name: "Sand", hex: "#B3A793"),
        .init(name: "Ivory", hex: "#D6CCBB"),
        .init(name: "Deep Slate", hex: "#354A54"),
        .init(name: "Storm Blue", hex: "#4B6876"),
        .init(name: "Dusty Blue", hex: "#7193A1"),
        .init(name: "Ice Blue", hex: "#A3BBC3"),
        .init(name: "Midnight", hex: "#3D4A67"),
        .init(name: "Steel Blue", hex: "#596A90"),
        .init(name: "Periwinkle", hex: "#8295BA"),
        .init(name: "Cloud Blue", hex: "#B7C3DC"),
        .init(name: "Dark Lavender", hex: "#51465F"),
        .init(name: "Amethyst", hex: "#76658B"),
        .init(name: "Lilac", hex: "#A08DB5"),
        .init(name: "Lavender", hex: "#C8B9D5"),
        
        // MARK: - True Red
        .init(name: "Dark Crimson", hex: "#8B0000"),
        .init(name: "Rich Red", hex: "#C00016"),
        .init(name: "Cherry Red", hex: "#E60023"),
        .init(name: "True Red", hex: "#FF3131"),
        .init(name: "Light Scarlet", hex: "#FF5757"),

        // MARK: - Muted Reds
        .init(name: "Dusty Red", hex: "#A34A4A"),
        .init(name: "Muted Rose", hex: "#B96565"),
        .init(name: "Soft Blush Red", hex: "#C98181"),
        .init(name: "Vintage Red", hex: "#8F4247"),
        .init(name: "Faded Rose", hex: "#D9A0A0"),

        // MARK: - Dark Cherry
        .init(name: "Deep Cherry", hex: "#560F20"),
        .init(name: "Black Cherry", hex: "#75152C"),
        .init(name: "Dark Raspberry", hex: "#981F39"),
        .init(name: "Cherry Wine", hex: "#B63850"),
        .init(name: "Soft Cherry", hex: "#D05D70"),

    ]
}

import SwiftUI

// MARK: - Aesthetic Palette Collections

struct AestheticPalette: Identifiable {
    let name: String
    let category: String
    let hexColors: [String]

    var id: String { name }

    var colors: [Color] {
        hexColors.map { Color(hex: $0) }
    }
}

enum AestheticPaletteLibrary {
    
    // MARK: - Tonal Collections

    static let tonal: [AestheticPalette] = [

        .init(
            name: "Cherry Noir",
            category: "Tonal",
            hexColors: [
                "#410C1B", "#75182D", "#A52A46",
                "#D34D6B", "#F19BAE"
            ]
        ),

        .init(
            name: "Black Cherry",
            category: "Tonal",
            hexColors: [
                "#2D101D", "#54172E", "#83284A",
                "#B04B70", "#D58BA8"
            ]
        ),

        .init(
            name: "Rosewater",
            category: "Tonal",
            hexColors: [
                "#744657", "#A56B7B", "#CA95A3",
                "#E6B9C3", "#F8DBDF"
            ]
        ),

        .init(
            name: "Strawberry Milk",
            category: "Tonal",
            hexColors: [
                "#93495B", "#BE7489", "#DB9EB0",
                "#F0C5D1", "#FFE4EA"
            ]
        ),

        .init(
            name: "Vintage Mauve",
            category: "Tonal",
            hexColors: [
                "#51404C", "#79606D", "#A08491",
                "#C7AAB7", "#E9D3DC"
            ]
        ),

        .init(
            name: "Plum Velvet",
            category: "Tonal",
            hexColors: [
                "#2D193B", "#4D2A60", "#74468B",
                "#A47BB3", "#D1B6DC"
            ]
        ),

        .init(
            name: "Lavender Haze",
            category: "Tonal",
            hexColors: [
                "#51456C", "#78688E", "#A394BD",
                "#CBC0DE", "#E9E2F4"
            ]
        ),

        .init(
            name: "Blue Hour",
            category: "Tonal",
            hexColors: [
                "#192B4B", "#2D4C73", "#5276A0",
                "#85A8C8", "#C3D9E9"
            ]
        ),

        .init(
            name: "Midnight Ink",
            category: "Tonal",
            hexColors: [
                "#192331", "#2D3E53", "#4C617B",
                "#8296AD", "#C3CFDA"
            ]
        ),

        .init(
            name: "Coastal Fog",
            category: "Tonal",
            hexColors: [
                "#3C6273", "#658C9D", "#91B3C0",
                "#BCD4DC", "#E0EDF0"
            ]
        ),

        .init(
            name: "Sage Atelier",
            category: "Tonal",
            hexColors: [
                "#304B40", "#527364", "#7F9F8C",
                "#B1C9B5", "#DFE9DB"
            ]
        ),

        .init(
            name: "Matcha Cream",
            category: "Tonal",
            hexColors: [
                "#52663A", "#798B54", "#A2B57A",
                "#CED9A7", "#E9EDCE"
            ]
        ),

        .init(
            name: "Olive Grove",
            category: "Tonal",
            hexColors: [
                "#3D4630", "#636C44", "#8E9766",
                "#BBC49A", "#E1E5C9"
            ]
        ),

        .init(
            name: "Forest Muse",
            category: "Tonal",
            hexColors: [
                "#143A34", "#235B4D", "#3F806B",
                "#79AD96", "#B9D7C5"
            ]
        ),

        .init(
            name: "Sea Glass",
            category: "Tonal",
            hexColors: [
                "#24655F", "#418B84", "#77B5AC",
                "#B0D7CE", "#E0F0E9"
            ]
        ),

        .init(
            name: "Terracotta",
            category: "Tonal",
            hexColors: [
                "#6D342B", "#98503C", "#C27459",
                "#DBA087", "#F1D0BB"
            ]
        ),

        .init(
            name: "Apricot Silk",
            category: "Tonal",
            hexColors: [
                "#9C5C45", "#C78261", "#E7A886",
                "#F5C9A9", "#FFE5CF"
            ]
        ),

        .init(
            name: "Honey Amber",
            category: "Tonal",
            hexColors: [
                "#745025", "#A67535", "#CFA054",
                "#E9C57E", "#F7E5B5"
            ]
        ),

        .init(
            name: "Buttercream",
            category: "Tonal",
            hexColors: [
                "#9C803C", "#C1A35A", "#E0C783",
                "#F3E0AC", "#FFF3D3"
            ]
        ),

        .init(
            name: "Espresso",
            category: "Tonal",
            hexColors: [
                "#34251F", "#5B4035", "#866354",
                "#B18C78", "#DDC1AA"
            ]
        ),

        .init(
            name: "Cocoa Rose",
            category: "Tonal",
            hexColors: [
                "#4A3033", "#795052", "#A87979",
                "#D3A5A1", "#F0D2CA"
            ]
        ),

        .init(
            name: "Pearl Grey",
            category: "Tonal",
            hexColors: [
                "#41434D", "#696C77", "#979AA4",
                "#C5C8D0", "#EBEBEE"
            ]
        ),

        .init(
            name: "Orchid Dusk",
            category: "Tonal",
            hexColors: [
                "#5C2D59", "#874A80", "#B56BA4",
                "#D89BCB", "#F1D0E8"
            ]
        ),

        .init(
            name: "Electric Raspberry",
            category: "Tonal",
            hexColors: [
                "#6C123F", "#A71C62", "#D82D85",
                "#F16AAA", "#FFC0DA"
            ]
        )
    ]

    // MARK: - Mixed Color Collections
    // Coordinated colors from different families

    static let mixed: [AestheticPalette] = [

        .init(
            name: "Midnight Romance",
            category: "Mixed",
            hexColors: [
                "#F0CEB0", "#B18D90", "#79383D",
                "#520609", "#0B0B30"
            ]
        ),

        .init(
            name: "Botanical Noir",
            category: "Mixed",
            hexColors: [
                "#656760", "#8A8582", "#9E9E94",
                "#9D838D", "#50152D", "#36141F"
            ]
        ),

        .init(
            name: "Salty Pink",
            category: "Mixed",
            hexColors: [
                "#F8D4C1", "#F0C4C2", "#D58C89",
                "#AE7F8A", "#9C8C85", "#6A6571"
            ]
        ),

        .init(
            name: "Coastal Linen",
            category: "Mixed",
            hexColors: [
                "#E6C4B7", "#FCDDD3", "#F2ECE1",
                "#B7D0CA", "#75B9BF"
            ]
        ),

        .init(
            name: "Pastel Story",
            category: "Mixed",
            hexColors: [
                "#EAC7C7", "#D5E3E8", "#E8A2A2",
                "#F7F5EB", "#A0C3D2", "#EAE0DA"
            ]
        ),

        .init(
            name: "Peach Dusk",
            category: "Mixed",
            hexColors: [
                "#FFC5A6", "#FDAC9B", "#DC8E90",
                "#A97882", "#58545F"
            ]
        ),

        .init(
            name: "Cafe Muse",
            category: "Mixed",
            hexColors: [
                "#39372F", "#777268", "#594B45",
                "#B7A99A", "#94786E"
            ]
        ),

        .init(
            name: "Autumn Library",
            category: "Mixed",
            hexColors: [
                "#4C342F", "#9A604D", "#C69A76",
                "#A3A48C", "#5C6A61", "#D9C9B5"
            ]
        ),

        .init(
            name: "Blueberry Blush",
            category: "Mixed",
            hexColors: [
                "#242B50", "#647DA0", "#B1C8D6",
                "#D6A6B5", "#F0D5D5"
            ]
        ),

        .init(
            name: "Garden Party",
            category: "Mixed",
            hexColors: [
                "#456957", "#91AD83", "#E5C9A7",
                "#DC9BA1", "#A05266"
            ]
        ),

        .init(
            name: "Citrus Editorial",
            category: "Mixed",
            hexColors: [
                "#35464B", "#82A9A5", "#F1D98A",
                "#EBAF83", "#B85F58"
            ]
        ),

        .init(
            name: "Lavender Cafe",
            category: "Mixed",
            hexColors: [
                "#483E50", "#82728B", "#BDA6C1",
                "#D8B4A2", "#F1E0D2"
            ]
        )
    ]

    // MARK: - All Collections

    static let all: [AestheticPalette] = tonal + mixed

    // MARK: - All New Shades

    static let shades: [TaskShade] = all.flatMap { palette in
        palette.hexColors.enumerated().map { index, hex in
            TaskShade(
                name: "\(palette.name) \(index + 1)",
                hex: hex
            )
        }
    }
}

// MARK: - Existing + New Colors

extension TaskPalette {
    static var allColors: [TaskShade] {
        var seen = Set<String>()

        return (colors + AestheticPaletteLibrary.shades).filter { shade in
            seen.insert(shade.hex.uppercased()).inserted
        }
    }
}



