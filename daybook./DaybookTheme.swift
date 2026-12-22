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

    static let presets: [DaybookTheme] = [
        .noir,
        .cherry,
        .midnight,
        .matcha,
        .lavender,
        .espresso,
        .ivory
    ]
}
