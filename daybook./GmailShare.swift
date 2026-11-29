//
//  Untitled.swift
//  daybook.
//
//  Created by Advita Rao on 11/29/26.
//


import Foundation
import AppKit

enum GmailShare {

    static func share(task: CalendarTask) {
        let subject = "Daybook Task: \(task.title)"

        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .full
        dateFormatter.timeStyle = .short

        let body = """
        Shared from Daybook

        Task: \(task.title)

        Starts: \(dateFormatter.string(from: task.start))
        Ends: \(dateFormatter.string(from: task.end))

        Notes:
        \(task.notes.isEmpty ? "No notes" : task.notes)

        """

        var components = URLComponents()
        components.scheme = "https"
        components.host = "mail.google.com"
        components.path = "/mail/"
        components.queryItems = [
            URLQueryItem(name: "view", value: "cm"),
            URLQueryItem(name: "fs", value: "1"),
            URLQueryItem(name: "su", value: subject),
            URLQueryItem(name: "body", value: body)
        ]

        guard let url = components.url else { return }
        NSWorkspace.shared.open(url)
    }
}
