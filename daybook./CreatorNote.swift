//
//  CreatorNote.swift
//  daybook.
//
//  Created by Advita Rao on 12/21/26.
//


import Foundation

struct CreatorNote: Identifiable, Codable {
    var id = UUID()
    var title: String = ""
    var hook: String = ""
    var body: String = ""
}

struct CreatorVideoIdea: Identifiable, Codable {
    var id = UUID()
    var title: String = ""
    var details: String = ""
    var isCompleted: Bool = false
}
