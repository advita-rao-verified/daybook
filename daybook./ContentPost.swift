//
//  ContentPost.swift
//  daybook.
//
//  Created by Advita Rao on 12/18/26.
//


import Foundation

enum ContentPlatform: String, Codable, CaseIterable, Identifiable {
    case instagram = "Instagram"
    case tiktok = "TikTok"
    case youtube = "YouTube"

    var id: String { rawValue }
}

enum ContentFormat: String, Codable, CaseIterable, Identifiable {
    case reel = "Reel"
    case carousel = "Carousel"
    case story = "Story"
    case video = "Video"
    case short = "Short"

    var id: String { rawValue }
}

enum ContentStatus: String, Codable, CaseIterable, Identifiable {
    case idea = "Idea"
    case scripting = "Scripting"
    case filming = "Filming"
    case editing = "Editing"
    case scheduled = "Scheduled"
    case published = "Published"

    var id: String { rawValue }
}

struct ContentPost: Identifiable, Codable {
    var id: UUID = UUID()
    var account: String = "byadvita"
    var title: String = ""
    var platform: ContentPlatform = .instagram
    var format: ContentFormat = .reel
    var status: ContentStatus = .idea

    var hook: String = ""
    var caption: String = ""
    var notes: String = ""

    var publishDate: Date = Date()
    var hasPublishDate: Bool = false
    var createdAt: Date = Date()
}
