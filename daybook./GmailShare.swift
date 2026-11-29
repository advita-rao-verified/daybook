//
//  Untitled.swift
//  daybook.
//
//  Created by Advita Rao on 11/29/26.
//


import Foundation
import AppKit

enum GmailShare {

    static func share(
        task: CalendarTask,
        tagName: String? = nil
    ) {
        let subject = "Daybook · \(task.title)"

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE, MMMM d, yyyy"

        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "h:mm a"

        let date = dateFormatter.string(from: task.start)
        let startTime = timeFormatter.string(from: task.start)
        let endTime = timeFormatter.string(from: task.end)

        let colorIndicator = colorEmoji(for: task.colorHex)

        var lines: [String] = [
            "DAYBOOK · TASK DETAILS",
            "",
            task.title,
            "",
            "▸ \(date)",
            "▸ \(startTime) – \(endTime)"
        ]

        if let tagName, !tagName.isEmpty {
            lines.append("\(colorIndicator) \(tagName)")
        }

        if !task.subtasks.isEmpty {
            lines += [
                "",
                "────────────────────",
                "CHECKLIST",
                ""
            ]

            for subtask in task.subtasks {
                let symbol = subtask.isDone ? "☑" : "☐"
                lines.append("\(symbol) \(subtask.title)")
            }
        }

        if !task.notes.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty {
            lines += [
                "",
                "────────────────────",
                "NOTES",
                "",
                task.notes
            ]
        }

        lines += [
            "",
            "────────────────────",
            "Shared from Daybook · noir."
        ]

        var components = URLComponents()
        components.scheme = "https"
        components.host = "mail.google.com"
        components.path = "/mail/"
        components.queryItems = [
            URLQueryItem(name: "view", value: "cm"),
            URLQueryItem(name: "fs", value: "1"),
            URLQueryItem(name: "su", value: subject),
            URLQueryItem(
                name: "body",
                value: lines.joined(separator: "\n")
            )
        ]

        guard let url = components.url else { return }
        NSWorkspace.shared.open(url)
    }

    private static func colorEmoji(for hex: String) -> String {
        let normalized = hex.uppercased()

        switch normalized {
        case "#FF0000", "#FF4D4D", "#B34C60":
            return "🔴"
        case "#FF9500", "#FFA500":
            return "🟠"
        case "#FFD60A", "#FFFF00":
            return "🟡"
        case "#34C759", "#00FF00":
            return "🟢"
        case "#007AFF", "#0000FF":
            return "🔵"
        case "#AF52DE", "#800080":
            return "🟣"
        default:
            return "◆"
        }
    }
}
