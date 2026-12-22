//
//  DaybookTheme.swift
//  daybook.
//
//  Created by Advita Rao on 12/21/26.
//


//
//  DaybookTheme.swift
//  daybook.
//
//  Created by Advita Rao on 12/21/26.
//

import SwiftUI

struct DaybookTheme: Identifiable, Codable, Equatable {

    var id: String
    var name: String

    var background: String
    var surface: String
    var field: String
    var grid: String
    var muted: String
    var accent: String
    var pale: String

    var isDark: Bool = true
}

extension DaybookTheme {

    // MARK: - Original Themes

    static let noir = DaybookTheme(
        id: "noir",
        name: "Noir",
        background: "#101013",
        surface: "#19191E",
        field: "#242027",
        grid: "#303036",
        muted: "#A99BA0",
        accent: "#B95760",
        pale: "#F4E9EC"
    )

    static let cherry = DaybookTheme(
        id: "cherry",
        name: "Cherry Noir",
        background: "#16090D",
        surface: "#251018",
        field: "#35151F",
        grid: "#48232E",
        muted: "#B9919D",
        accent: "#D13450",
        pale: "#FFE8EE"
    )

    static let midnight = DaybookTheme(
        id: "midnight",
        name: "Midnight",
        background: "#0D1320",
        surface: "#151E2E",
        field: "#202D43",
        grid: "#30405A",
        muted: "#98A9C3",
        accent: "#638BD0",
        pale: "#E7EEFF"
    )

    static let matcha = DaybookTheme(
        id: "matcha",
        name: "Matcha",
        background: "#111912",
        surface: "#202C21",
        field: "#2B392B",
        grid: "#394B39",
        muted: "#A0B29A",
        accent: "#83A878",
        pale: "#E6F0DF"
    )

    static let lavender = DaybookTheme(
        id: "lavender",
        name: "Lavender",
        background: "#191321",
        surface: "#292037",
        field: "#382B49",
        grid: "#48395B",
        muted: "#B4A1C9",
        accent: "#A48AC9",
        pale: "#F0E7FA"
    )

    static let espresso = DaybookTheme(
        id: "espresso",
        name: "Espresso",
        background: "#19120F",
        surface: "#291E18",
        field: "#39291F",
        grid: "#4C392D",
        muted: "#BAA08F",
        accent: "#B98A65",
        pale: "#F5E6D8"
    )

    static let ivory = DaybookTheme(
        id: "ivory",
        name: "Ivory",
        background: "#F4F0E9",
        surface: "#EAE3D9",
        field: "#DED5C9",
        grid: "#CEC3B5",
        muted: "#796B60",
        accent: "#A48169",
        pale: "#42352D",
        isDark: false
    )

    // MARK: - Extended Themes

    static let obsidian = DaybookTheme(
        id: "obsidian",
        name: "Obsidian",
        background: "#09090B",
        surface: "#18181B",
        field: "#27272A",
        grid: "#343438",
        muted: "#929298",
        accent: "#A1A1AA",
        pale: "#FAFAFA"
    )

    static let bordeaux = DaybookTheme(
        id: "bordeaux",
        name: "Bordeaux",
        background: "#200D15",
        surface: "#341520",
        field: "#492332",
        grid: "#593040",
        muted: "#BA8C9E",
        accent: "#A63D5C",
        pale: "#F9DFE8"
    )

    static let rosewater = DaybookTheme(
        id: "rosewater",
        name: "Rosewater",
        background: "#FFF1F3",
        surface: "#F4DCE3",
        field: "#EBC8D4",
        grid: "#DAB5C2",
        muted: "#896473",
        accent: "#B95D80",
        pale: "#593344",
        isDark: false
    )

    static let mocha = DaybookTheme(
        id: "mocha",
        name: "Mocha",
        background: "#211813",
        surface: "#30231C",
        field: "#49352A",
        grid: "#594236",
        muted: "#B49A88",
        accent: "#C49A7C",
        pale: "#F4E3D5"
    )

    static let ocean = DaybookTheme(
        id: "ocean",
        name: "Ocean",
        background: "#091C23",
        surface: "#122C35",
        field: "#1C404A",
        grid: "#29515D",
        muted: "#88ADB6",
        accent: "#4EA6B5",
        pale: "#DDF5F7"
    )

    static let sage = DaybookTheme(
        id: "sage",
        name: "Sage",
        background: "#EDF1E8",
        surface: "#DCE5D6",
        field: "#CBD8C2",
        grid: "#BAC9B1",
        muted: "#62735B",
        accent: "#63835D",
        pale: "#30452C",
        isDark: false
    )

    static let amethyst = DaybookTheme(
        id: "amethyst",
        name: "Amethyst",
        background: "#150D23",
        surface: "#251638",
        field: "#392451",
        grid: "#493366",
        muted: "#AF97C9",
        accent: "#9D6CE0",
        pale: "#EEE0FF"
    )

    static let peach = DaybookTheme(
        id: "peach",
        name: "Peach",
        background: "#FFF3E9",
        surface: "#F9E2D2",
        field: "#EFCDB6",
        grid: "#E1BCA4",
        muted: "#936B54",
        accent: "#C47651",
        pale: "#633E30",
        isDark: false
    )

    static let slate = DaybookTheme(
        id: "slate",
        name: "Slate",
        background: "#141A21",
        surface: "#202A35",
        field: "#303D4D",
        grid: "#405063",
        muted: "#9AAABB",
        accent: "#8CA4BF",
        pale: "#E4EDF7"
    )

    static let champagne = DaybookTheme(
        id: "champagne",
        name: "Champagne",
        background: "#F8F4EB",
        surface: "#EDE5D5",
        field: "#E2D5BC",
        grid: "#D0C2A5",
        muted: "#807359",
        accent: "#A58A50",
        pale: "#51452F",
        isDark: false
    )

    // MARK: - All Available Themes

    static let presets: [DaybookTheme] = [
        .noir,
        .cherry,
        .midnight,
        .matcha,
        .lavender,
        .espresso,
        .ivory,
        .obsidian,
        .bordeaux,
        .rosewater,
        .mocha,
        .ocean,
        .sage,
        .amethyst,
        .peach,
        .slate,
        .champagne
    ]
}
